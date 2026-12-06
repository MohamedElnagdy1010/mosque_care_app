import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/khadem_colors.dart';
import '../../data/repositories/public_needs_repository.dart';
import '../../domain/services/impact_needs_summary.dart';
import '../cubit/public_needs_cubit.dart';
import '../cubit/public_needs_state.dart';

class ImpactDetailedStatsSection extends StatelessWidget {
  const ImpactDetailedStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PublicNeedsCubit(PublicNeedsRepository(context.read<ApiClient>()))
            ..loadNeeds(),
      child: const _ImpactChartSection(),
    );
  }
}

class _ImpactChartSection extends StatelessWidget {
  const _ImpactChartSection();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PublicNeedsCubit>().state;
    final loading =
        state.status == PublicNeedsStatus.initial ||
        state.status == PublicNeedsStatus.loading;
    final failed = state.status == PublicNeedsStatus.failure;
    final refresh = context.read<PublicNeedsCubit>().refresh;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: KhademColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أثر الخدمات',
                        style: TextStyle(
                          color: KhademColors.ink,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'الاحتياجات المنشورة حسب الحالة والتصنيف',
                        style: TextStyle(
                          color: KhademColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'تحديث إحصائيات الاحتياجات',
                  onPressed: loading ? null : refresh,
                  icon: const Icon(Icons.refresh_rounded),
                  color: KhademColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (loading)
              const LinearProgressIndicator(
                semanticsLabel: 'جاري تحديث إحصائيات الاحتياجات',
              ),
            if (failed)
              Text(
                state.needs.isEmpty
                    ? 'تعذر تحميل إحصائيات الاحتياجات. حاول التحديث.'
                    : 'تعذر التحديث. الأرقام المعروضة من آخر تحميل ناجح.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (state.needs.isNotEmpty)
              _ImpactNeedsChart(
                summary: ImpactNeedsSummary.fromNeeds(state.needs),
              )
            else if (!loading && !failed)
              const Text(
                'لا توجد احتياجات منشورة حالياً.',
                style: TextStyle(color: KhademColors.muted),
              ),
          ],
        ),
      ),
    );
  }
}

extension on ImpactNeedStatus {
  String get label => switch (this) {
    ImpactNeedStatus.underReview => 'قيد المراجعة',
    ImpactNeedStatus.inProgress => 'قيد التنفيذ',
    ImpactNeedStatus.completed => 'مكتملة',
    ImpactNeedStatus.other => 'حالات أخرى',
  };

  Color get color => switch (this) {
    ImpactNeedStatus.underReview => KhademColors.accent,
    ImpactNeedStatus.inProgress => KhademColors.evergreen,
    ImpactNeedStatus.completed => KhademColors.primary,
    ImpactNeedStatus.other => KhademColors.muted,
  };
}

class _ImpactNeedsChart extends StatelessWidget {
  const _ImpactNeedsChart({required this.summary});

  final ImpactNeedsSummary summary;

  @override
  Widget build(BuildContext context) {
    final number = MaterialLocalizations.of(context).formatDecimal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${number(summary.totals.total)} احتياج منشور',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: KhademColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final status in ImpactNeedStatus.values)
              if (status != ImpactNeedStatus.other ||
                  summary.totals.count(status) > 0)
                Chip(
                  visualDensity: VisualDensity.compact,
                  side: const BorderSide(color: KhademColors.outline),
                  backgroundColor: KhademColors.background,
                  avatar: CircleAvatar(backgroundColor: status.color),
                  label: Text(
                    '${status.label} ${number(summary.totals.count(status))}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
          ],
        ),
        const Divider(height: 22, color: KhademColors.outline),
        for (final group in summary.groups)
          _ImpactBar(group: group, maximum: summary.largestGroup),
      ],
    );
  }
}

class _ImpactBar extends StatelessWidget {
  const _ImpactBar({required this.group, required this.maximum});

  final ImpactNeedGroup group;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    final number = MaterialLocalizations.of(context).formatDecimal;
    final counts = [
      for (final status in ImpactNeedStatus.values)
        if (status != ImpactNeedStatus.other || group.count(status) > 0)
          '${status.label} ${number(group.count(status))}',
    ].join('، ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        excludeSemantics: true,
        label: '${group.label}، ${number(group.total)}. $counts',
        child: Tooltip(
          message: counts,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(number(group.total)),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: ColoredBox(
                  color: KhademColors.mint,
                  child: SizedBox(
                    height: 9,
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: group.total / maximum,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final status in ImpactNeedStatus.values)
                            if (group.count(status) > 0)
                              Expanded(
                                flex: group.count(status),
                                child: ColoredBox(color: status.color),
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
