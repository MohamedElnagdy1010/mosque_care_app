import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mosque_care_app/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:mosque_care_app/features/inventory/presentation/widgets/inventory_category_selector.dart';
import 'package:mosque_care_app/features/inventory/presentation/widgets/inventory_subservice_picker.dart';
import 'package:mosque_care_app/features/requests/data/models/service_catalog_model.dart';

const _hvac = ServiceCatalogCategory(
  key: 'hvac',
  name: 'التكييف',
  items: [
    ServiceCatalogItem(key: 'fault', name: 'المكيف لا يعمل'),
    ServiceCatalogItem(key: 'cleaning', name: 'تنظيف المكيف'),
    ServiceCatalogItem(key: 'gas', name: 'تعبئة فريون'),
    ServiceCatalogItem(key: 'water', name: 'تسريب ماء'),
    ServiceCatalogItem(key: 'noise', name: 'صوت مزعج'),
    ServiceCatalogItem(key: 'other', name: 'أخرى'),
  ],
);

void main() {
  testWidgets('selects multiple subservices in an iPhone-sized RTL sheet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = InventoryCubit();
    addTearDown(cubit.close);
    final groupId = cubit.state.entries.single.groupId;
    cubit.selectCategory(
      groupId,
      categoryKey: _hvac.key,
      categoryName: _hvac.name,
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 44, bottom: 34),
              textScaler: const TextScaler.linear(1.3),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: Scaffold(
            body: BlocBuilder<InventoryCubit, InventoryState>(
              builder: (context, state) => ListView(
                children: [
                  InventoryCategorySelector(
                    entries: state.groups[groupId]!,
                    categories: const [_hvac],
                    selectionLimit: state.selectionLimit(
                      state.groups[groupId]!.length,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('اختيار الخدمات الفرعية'));
    await tester.pumpAndSettle();
    for (final item in _hvac.items) {
      final tile = find.widgetWithText(CheckboxListTile, item.name);
      final list = find.descendant(
        of: find.byType(InventorySubservicePicker),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(tile, 75, scrollable: list);
      await tester.pumpAndSettle();
      expect(tile.hitTestable(), findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('الحد 5 خدمات فرعية'), findsOneWidget);
    await tester.tap(find.text('تأكيد الاختيار'));
    await tester.pumpAndSettle();
    expect(cubit.state.entries.map((entry) => entry.item.itemKey), [
      'fault',
      'cleaning',
      'gas',
      'water',
      'noise',
    ]);
    expect(tester.takeException(), isNull);
  });

  test(
    'shares ten photos within a group and preserves retained items',
    () async {
      final cubit = InventoryCubit();
      addTearDown(cubit.close);
      final groupId = cubit.state.entries.single.groupId;
      cubit.selectCategory(
        groupId,
        categoryKey: _hvac.key,
        categoryName: _hvac.name,
      );
      expect(
        cubit.selectGroupItems(groupId, {
          'fault': 'المكيف لا يعمل',
          'gas': 'تعبئة فريون',
        }),
        isTrue,
      );
      final [first, second] = cubit.state.entries;
      cubit.updateItem(second.id, qtyTotal: 3, qtyDamaged: 1);
      expect(
        cubit.addPhotos(first.id, [
          for (var i = 0; i < 8; i++) XFile('fault-$i.jpg'),
        ]),
        8,
      );
      expect(
        cubit.addPhotos(second.id, [
          XFile('gas-1.jpg'),
          XFile('gas-2.jpg'),
          XFile('gas-3.jpg'),
        ]),
        2,
      );
      expect(cubit.addPhotos(second.id, [XFile('extra.jpg')]), 0);

      cubit.selectGroupItems(groupId, {
        'gas': 'تعبئة فريون',
        'water': 'تسريب ماء',
      });
      final [retained, replacement] = cubit.state.entries;
      expect(retained.id, second.id);
      expect(retained.item.qtyTotal, 3);
      expect(retained.item.qtyDamaged, 1);
      expect(retained.photos.map((p) => p.path), ['gas-1.jpg', 'gas-2.jpg']);
      expect(replacement.photos, isEmpty);
      expect(cubit.addPhotos(first.id, [XFile('late.jpg')]), 0);
      expect(cubit.addPhotos(replacement.id, [XFile('water-1.jpg')]), 1);
      expect(
        cubit.selectGroupItems(groupId, {
          for (final item in _hvac.items) item.key: item.name,
        }),
        isFalse,
      );

      cubit.addItem();
      expect(cubit.state.groups.length, 2);
      expect(cubit.state.totalPhotos, 3);
    },
  );
}
