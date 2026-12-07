import 'package:flutter/material.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';

import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../cubit/inventory_cubit.dart';
import 'inventory_photo_grid.dart';

class InventoryPhotoPicker extends StatefulWidget {
  const InventoryPhotoPicker({
    super.key,
    required this.entry,
    required this.remainingPhotos,
  });

  final InventoryEntry entry;
  final int remainingPhotos;

  @override
  State<InventoryPhotoPicker> createState() => _InventoryPhotoPickerState();
}

class _InventoryPhotoPickerState extends State<InventoryPhotoPicker> {
  final ImagePicker _picker = ImagePicker();

  bool _isPicking = false;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  static const _maxFileSize = 5 * 1024 * 1024;

  static const _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _isValidPhoto(XFile photo) async {
    try {
      final extension = photo.name.split('.').last.toLowerCase();

      if (!_allowedExtensions.contains(extension)) {
        return false;
      }

      final size = await photo.length();

      return size > 0 && size <= _maxFileSize;
    } catch (error) {
      logHandledError('Pick an inventory photo', error);
      return false;
    }
  }

  Future<void> _pickPhotos(ImageSource source) async {
    final remaining = widget.remainingPhotos;
    if (_isPicking || remaining <= 0) return;

    final cubit = context.read<InventoryCubit>();
    final entryId = widget.entry.id;

    setState(() => _isPicking = true);

    try {
      final List<XFile> photos;
      if (source == ImageSource.gallery && remaining > 1) {
        photos = await _picker.pickMultiImage(
          limit: remaining,
          imageQuality: 85,
          maxWidth: 1600,
        );
      } else {
        final photo = await _picker.pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 1600,
        );
        photos = [?photo];
      }

      if (!mounted || cubit.isClosed || photos.isEmpty) return;

      final valid = <XFile>[];
      for (final photo in photos) {
        if (await _isValidPhoto(photo)) valid.add(photo);
      }
      if (!mounted || cubit.isClosed) return;

      final added = cubit.addPhotos(entryId, valid);
      if (valid.length != photos.length) {
        _showMessage('تُقبل صور JPEG وPNG وWebP حتى 5 MB لكل صورة.');
      }
      if (added < valid.length) {
        _showMessage('تم تخطي الصور المكررة أو التي تتجاوز الحد المتاح.');
      }
    } catch (error) {
      logHandledError('Pick inventory photos', error);
      _showMessage('تعذر اختيار الصور.');
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final cubit = context.read<InventoryCubit>();

    final canPick = widget.remainingPhotos > 0 && !_isPicking;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.photo_library_outlined, color: _gold, size: 21),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'صور التوثيق',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (entry.photos.isNotEmpty) ...[
          InventoryPhotoGrid(
            photos: entry.photos,
            onRemove: _isPicking
                ? null
                : (path) => cubit.removePhoto(entry.id, path),
          ),
          const SizedBox(height: 12),
        ],
        if (_isPicking) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canPick
                    ? () => _pickPhotos(ImageSource.camera)
                    : null,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('الكاميرا'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canPick
                    ? () => _pickPhotos(ImageSource.gallery)
                    : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('المعرض'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'المتاح للمجموعة ${widget.remainingPhotos} صور. الحد 5 MB للصورة.',
          style: const TextStyle(color: KhademColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}
