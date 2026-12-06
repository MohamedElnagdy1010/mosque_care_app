import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/widgets/auth_guard.dart';
import '../../../mosques/domain/entities/mosque.dart';
import '../../../mosques/presentation/pages/mosque_picker_route.dart';
import '../../data/repositories/inventory_repository.dart';
import '../cubit/inventory_history_cubit.dart';
import '../widgets/inventory_history_page.dart';
import '../widgets/inventory_load_error.dart';

class InventoryHistoryScreen extends StatelessWidget {
  const InventoryHistoryScreen({super.key, this.initialMosque});

  final Mosque? initialMosque;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      builder: (context) => BlocProvider(
        create: (context) => InventoryHistoryCubit(
          InventoryRepository(context.read<ApiClient>()),
          mosque: initialMosque,
        )..refresh(),
        child: const _InventoryHistoryContent(),
      ),
    );
  }
}

class _InventoryHistoryContent extends StatelessWidget {
  const _InventoryHistoryContent();

  Future<void> _chooseMosque(BuildContext context) async {
    final mosque = await pickMosque(context);
    if (context.mounted && mosque != null) {
      await context.read<InventoryHistoryCubit>().filterByMosque(mosque);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل توثيقاتي'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'تحديث السجل',
            onPressed: context.read<InventoryHistoryCubit>().refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<InventoryHistoryCubit, InventoryHistoryState>(
          builder: (context, state) {
            final cubit = context.read<InventoryHistoryCubit>();
            final mosque = state.mosque;
            final result = state.result;
            final error = state.error;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _chooseMosque(context),
                        icon: const Icon(Icons.filter_alt_outlined),
                        label: const Text('تصفية بالمسجد'),
                      ),
                      if (mosque != null)
                        InputChip(
                          label: Text(mosque.name),
                          onDeleted: () => cubit.filterByMosque(null),
                          deleteButtonTooltipMessage: 'إلغاء التصفية',
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch ((result, error)) {
                    (final page?, _) => InventoryHistoryPage(
                      key: ValueKey((mosque?.id, page.page)),
                      page: page,
                      onPageSelected: cubit.openPage,
                      onRefresh: cubit.refresh,
                    ),
                    (_, final message?) => InventoryLoadError(
                      message: message,
                      onRetry: cubit.refresh,
                    ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
