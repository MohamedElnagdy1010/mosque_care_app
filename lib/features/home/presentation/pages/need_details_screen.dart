import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/repositories/public_needs_repository.dart';
import '../../domain/entities/public_need.dart';
import '../../domain/services/public_need_category_mapper.dart';
import '../cubit/public_needs_cubit.dart';
import '../cubit/public_needs_state.dart';
import '../models/user_role.dart';
import '../widgets/active_needs_summary.dart';
import '../widgets/public_mosque_need_card.dart';

class NeedDetailsScreen extends StatelessWidget {
  const NeedDetailsScreen({
    super.key,
    required this.title,
    required this.items,
    this.categoryId,
    required this.role,
    this.assignedMosqueId,
  });

  final String title;
  final List<String> items;
  final String? categoryId;
  final UserRole role;
  final String? assignedMosqueId;

  @override
  Widget build(BuildContext context) {
    final id = categoryId;

    if (id == null || !PublicNeedCategoryMapper.isSupported(id)) {
      return Scaffold(
        appBar: AppBar(title: Text(title), centerTitle: true),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'لم يتم ربط بيانات هذا القسم بعد',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return BlocProvider(
      create: (context) =>
          PublicNeedsCubit(PublicNeedsRepository(context.read<ApiClient>()))
            ..loadNeeds(),
      child: BlocBuilder<PublicNeedsCubit, PublicNeedsState>(
        builder: (context, state) {
          final needs = PublicNeedCategoryMapper.filter(state.activeNeeds, id);

          final groupedNeeds = <int, List<PublicNeed>>{};

          for (final need in needs) {
            groupedNeeds.putIfAbsent(need.mosqueId, () => []).add(need);
          }

          final itemMosques = <String, Set<int>>{};

          for (final need in needs) {
            itemMosques
                .putIfAbsent(need.name, () => <int>{})
                .add(need.mosqueId);
          }

          final itemCounts = {
            for (final entry in itemMosques.entries)
              entry.key: entry.value.length,
          };

          final mosqueGroups = groupedNeeds.values.toList();

          mosqueGroups.sort((a, b) {
            final first = a.where((need) => need.isHighPriority).length;

            final second = b.where((need) => need.isHighPriority).length;

            return second.compareTo(first);
          });

          return Scaffold(
            backgroundColor: KhademColors.background,
            appBar: AppBar(
              title: Text(title),
              centerTitle: true,
              backgroundColor: KhademColors.background,
            ),
            bottomNavigationBar:
                state.status == PublicNeedsStatus.success &&
                    itemCounts.isNotEmpty
                ? ActiveNeedsSummary(itemCounts: itemCounts)
                : null,
            body: _buildBody(context, state, mosqueGroups),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PublicNeedsState state,
    List<List<PublicNeed>> mosqueGroups,
  ) {
    if (state.status == PublicNeedsStatus.initial ||
        state.status == PublicNeedsStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: KhademColors.accent),
      );
    }

    if (state.status == PublicNeedsStatus.failure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 40),
            const SizedBox(height: 12),
            const Text('تعذر تحميل الاحتياجات'),
            TextButton.icon(
              onPressed: () => context.read<PublicNeedsCubit>().loadNeeds(),
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PublicNeedsCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: mosqueGroups.isEmpty ? 2 : mosqueGroups.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _MosqueCountCard(count: mosqueGroups.length);
          }

          if (mosqueGroups.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'لا توجد احتياجات قائمة في هذا القسم حاليًا',
                textAlign: TextAlign.center,
              ),
            );
          }

          final needs = mosqueGroups[index - 1];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PublicMosqueNeedCard(
              mosqueName: needs.first.mosqueName.isNotEmpty
                  ? needs.first.mosqueName
                  : 'مسجد غير محدد الاسم',
              needs: needs,
            ),
          );
        },
      ),
    );
  }
}

class _MosqueCountCard extends StatelessWidget {
  const _MosqueCountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: KhademColors.primary,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'إجمالي المساجد المحتاجة',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
