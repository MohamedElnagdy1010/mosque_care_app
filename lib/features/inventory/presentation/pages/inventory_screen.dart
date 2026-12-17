import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/widgets/auth_guard.dart';
import '../../../mosques/domain/entities/mosque.dart';
import '../../../mosques/presentation/pages/mosque_picker_route.dart';
import '../../../requests/data/repositories/request_photo_repository.dart';
import '../../../requests/data/repositories/service_catalog_repository.dart';
import '../../../requests/presentation/cubit/catalog/catalog_cubit.dart';
import '../../../requests/presentation/cubit/catalog/catalog_state.dart';
import '../../../requests/presentation/widgets/request_supervisor_fields.dart';
import '../../data/models/inventory_submission_model.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../data/services/inventory_submission_service.dart';
import '../../domain/entities/inventory_draft.dart';
import '../cubit/inventory_cubit.dart';
import '../widgets/inventory_category_selector.dart';
import '../widgets/inventory_load_error.dart';
import 'inventory_history_screen.dart';
import 'inventory_review_screen.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      builder: (context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => InventoryCubit()),
          BlocProvider(
            create: (context) => CatalogCubit(
              ServiceCatalogRepository(context.read<ApiClient>()),
            )..loadCatalog(),
          ),
        ],
        child: const _InventoryContent(),
      ),
    );
  }
}

class _InventoryContent extends StatefulWidget {
  const _InventoryContent();

  @override
  State<_InventoryContent> createState() => _InventoryContentState();
}

class _InventoryContentState extends State<_InventoryContent> {
  static const _ink = KhademColors.ink;
  static const _background = KhademColors.background;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  Mosque? _selectedMosque;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().state.user;
    _nameController.text = user?.displayName.trim() ?? '';
    final phone = user?.phone.trim().replaceFirst(
      RegExp(r'^\+966(?=5\d{8}$)'),
      '0',
    );
    if (phone != null && RegExp(r'^05\d{8}$').hasMatch(phone)) {
      _phoneController.text = phone;
    }
  }

  Future<void> _chooseMosque() async {
    final selected = await pickMosque(context);

    if (!mounted || selected == null) return;

    setState(() {
      _selectedMosque = selected;
    });
  }

  Future<void> _reviewInventory(InventoryState state) async {
    final mosque = _selectedMosque;
    final draft = InventoryDraft(
      mosqueId: int.tryParse(mosque?.id ?? '') ?? 0,
      supervisorName: _nameController.text,
      supervisorPhone: _phoneController.text,
      items: state.entries.map((entry) => entry.item).toList(),
    );

    final error = draft.validate();

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    FocusScope.of(context).unfocus();

    final apiClient = context.read<ApiClient>();

    final submissionService = InventorySubmissionService(
      photoRepository: RequestPhotoRepository(apiClient),
      inventoryRepository: InventoryRepository(apiClient),
    );

    final entries = List<InventoryEntry>.unmodifiable(state.entries);

    final itemPhotos = entries
        .map((entry) => entry.photos.toList())
        .toList(growable: false);

    final result = await Navigator.of(context).push<InventorySubmissionResult>(
      MaterialPageRoute<InventorySubmissionResult>(
        builder: (_) => AuthGuard(
          builder: (_) => InventoryReviewScreen(
            draft: draft,
            mosque: mosque!,
            entries: entries,
            onConfirm: () {
              return submissionService.submit(
                draft: draft,
                itemPhotos: itemPhotos,
              );
            },
          ),
        ),
      ),
    );

    if (!mounted || result == null) return;

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('توثيق الموجودات'),
        centerTitle: true,
        backgroundColor: _background,
        foregroundColor: _ink,
        actions: [
          IconButton(
            tooltip: 'سجل توثيقاتي',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    InventoryHistoryScreen(initialMosque: _selectedMosque),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final catalogState = context.watch<CatalogCubit>().state;

    if (catalogState is! CatalogLoaded) {
      return catalogState is CatalogError
          ? InventoryLoadError(
              message: catalogState.message,
              onRetry: context.read<CatalogCubit>().loadCatalog,
            )
          : const Center(child: CircularProgressIndicator());
    }

    final categories = catalogState.catalog.categories
        .where((category) => category.items.isNotEmpty)
        .toList();

    if (categories.isEmpty) {
      return const Center(child: Text('لا توجد خدمات متاحة للتوثيق حاليًا.'));
    }

    return BlocBuilder<InventoryCubit, InventoryState>(
      builder: (context, state) {
        final cubit = context.read<InventoryCubit>();

        return ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بيانات المسجد',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_selectedMosque != null) ...[
                    Text(_selectedMosque!.name),
                    Text(_selectedMosque!.neighborhood),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: _chooseMosque,
                    icon: const Icon(Icons.mosque_outlined),
                    label: Text(
                      _selectedMosque == null
                          ? 'اختيار المسجد'
                          : 'تغيير المسجد',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            RequestSupervisorFields(
              nameController: _nameController,
              phoneController: _phoneController,
              title: 'بيانات المشرف',
            ),
            const SizedBox(height: 20),
            Text(
              'الموجودات (${state.entries.length}/${InventoryDraft.maxItems})',
              style: const TextStyle(
                color: _ink,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final group in state.groups.entries)
              InventoryCategorySelector(
                key: ValueKey(group.key),
                entries: group.value,
                categories: categories,
                selectionLimit: state.selectionLimit(group.value.length),
              ),
            OutlinedButton.icon(
              onPressed: state.canAdd ? cubit.addItem : null,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('إضافة مجموعة أخرى'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _reviewInventory(state),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('مراجعة التوثيق'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}
