import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/inventory_draft.dart';
import '../../domain/entities/inventory_item_draft.dart';
import '../../domain/policies/inventory_photo_policy.dart';

class InventoryEntry {
  InventoryEntry({
    required this.id,
    int? groupId,
    required this.item,
    List<XFile> photos = const [],
  }) : groupId = groupId ?? id,
       photos = List.unmodifiable(photos);

  static const int maxPhotos = InventoryPhotoPolicy.maxPhotosPerItem;

  final int id;
  final int groupId;
  final InventoryItemDraft item;
  final List<XFile> photos;

  bool get canAddPhoto => photos.length < maxPhotos;
  int get remainingPhotos => maxPhotos - photos.length;

  InventoryEntry copyWith({InventoryItemDraft? item, List<XFile>? photos}) {
    return InventoryEntry(
      id: id,
      groupId: groupId,
      item: item ?? this.item,
      photos: photos ?? this.photos,
    );
  }
}

class InventoryState {
  InventoryState({List<InventoryEntry> entries = const []})
    : entries = List.unmodifiable(entries);

  static const maxItemsPerGroup = 5;
  static const maxPhotosPerGroup = InventoryPhotoPolicy.maxPhotosPerItem;

  final List<InventoryEntry> entries;

  Map<int, List<InventoryEntry>> get groups {
    final groups = <int, List<InventoryEntry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(entry.groupId, () => []).add(entry);
    }
    return groups;
  }

  bool get canAdd => entries.length < InventoryDraft.maxItems;

  int selectionLimit(int groupSize) => math.min(
    maxItemsPerGroup,
    InventoryDraft.maxItems - entries.length + groupSize,
  );

  int get totalQuantity =>
      entries.fold(0, (sum, entry) => sum + entry.item.qtyTotal);

  int get damagedQuantity =>
      entries.fold(0, (sum, entry) => sum + entry.item.qtyDamaged);

  int get totalPhotos =>
      entries.fold(0, (sum, entry) => sum + entry.photos.length);
}

class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit() : super(InventoryState()) {
    addItem();
  }

  int _nextId = 0;

  void addItem() {
    if (isClosed || !state.canAdd) return;
    emit(
      InventoryState(
        entries: [
          ...state.entries,
          InventoryEntry(id: _nextId++, item: const InventoryItemDraft()),
        ],
      ),
    );
  }

  void removeGroup(int groupId) {
    if (isClosed) return;
    emit(
      InventoryState(
        entries: state.entries
            .where((entry) => entry.groupId != groupId)
            .toList(),
      ),
    );
  }

  void updateItem(
    int id, {
    String? title,
    int? qtyTotal,
    int? qtyDamaged,
    String? notes,
  }) {
    if (isClosed) return;
    emit(
      InventoryState(
        entries: [
          for (final entry in state.entries)
            if (entry.id == id)
              entry.copyWith(
                item: entry.item.copyWith(
                  title: title,
                  qtyTotal: qtyTotal,
                  qtyDamaged: qtyDamaged,
                  notes: notes,
                ),
              )
            else
              entry,
        ],
      ),
    );
  }

  void selectCategory(
    int groupId, {
    required String categoryKey,
    required String categoryName,
  }) {
    if (isClosed) return;
    final previous = state.groups[groupId];
    if (previous == null || previous.first.item.categoryKey == categoryKey) {
      return;
    }

    _replaceGroup(groupId, previous.first.id, [
      InventoryEntry(
        id: _nextId++,
        groupId: groupId,
        item: InventoryItemDraft(
          categoryKey: categoryKey,
          categoryName: categoryName,
        ),
      ),
    ]);
  }

  bool selectGroupItems(int groupId, Map<String, String> selected) {
    if (isClosed) return false;
    final previous = state.groups[groupId];
    if (previous == null ||
        previous.first.item.categoryKey.isEmpty ||
        selected.length > state.selectionLimit(previous.length)) {
      return false;
    }

    final category = previous.first.item;
    final retained = {for (final entry in previous) entry.item.itemKey: entry};
    final updated = [
      for (final MapEntry(key: key, value: name) in selected.entries)
        retained[key] ??
            InventoryEntry(
              id: _nextId++,
              groupId: groupId,
              item: InventoryItemDraft(
                categoryKey: category.categoryKey,
                categoryName: category.categoryName,
                itemKey: key,
                title: key == 'other' ? '' : name,
              ),
            ),
    ];
    if (updated.isEmpty) {
      updated.add(
        InventoryEntry(
          id: _nextId++,
          groupId: groupId,
          item: InventoryItemDraft(
            categoryKey: category.categoryKey,
            categoryName: category.categoryName,
          ),
        ),
      );
    }
    _replaceGroup(groupId, previous.first.id, updated);
    return true;
  }

  void _replaceGroup(
    int groupId,
    int firstEntryId,
    List<InventoryEntry> updated,
  ) {
    emit(
      InventoryState(
        entries: [
          for (final entry in state.entries)
            if (entry.id == firstEntryId)
              ...updated
            else if (entry.groupId != groupId)
              entry,
        ],
      ),
    );
  }

  int addPhotos(int id, List<XFile> photos) {
    if (isClosed || photos.isEmpty) return 0;
    final entry = state.entries.where((entry) => entry.id == id).firstOrNull;
    if (entry == null) return 0;
    final group = state.groups[entry.groupId]!;
    final remaining =
        InventoryState.maxPhotosPerGroup -
        group.fold<int>(0, (sum, entry) => sum + entry.photos.length);
    final paths = entry.photos.map((photo) => photo.path).toSet();
    final added = photos
        .where((photo) => paths.add(photo.path))
        .take(remaining)
        .toList();
    if (added.isEmpty) return 0;

    _replacePhotos(id, [...entry.photos, ...added]);
    return added.length;
  }

  void removePhoto(int id, String photoPath) {
    if (isClosed) return;
    final entry = state.entries.where((entry) => entry.id == id).firstOrNull;
    if (entry == null) return;
    _replacePhotos(
      id,
      entry.photos.where((photo) => photo.path != photoPath).toList(),
    );
  }

  void clearPhotos(int id) {
    if (!isClosed) _replacePhotos(id, const []);
  }

  void _replacePhotos(int id, List<XFile> photos) {
    emit(
      InventoryState(
        entries: [
          for (final entry in state.entries)
            if (entry.id == id) entry.copyWith(photos: photos) else entry,
        ],
      ),
    );
  }

  void reset() {
    if (isClosed) return;
    emit(InventoryState());
    addItem();
  }
}
