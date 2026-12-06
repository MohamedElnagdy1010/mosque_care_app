import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/catalog/need_categories.dart';
import '../../data/repositories/public_needs_repository.dart';
import '../../domain/services/public_need_category_mapper.dart';
import '../cubit/public_needs_cubit.dart';
import '../cubit/public_needs_state.dart';
import '../models/user_role.dart';
import '../pages/need_details_screen.dart';
import 'home_need_card.dart';

class HomeNeedsSection extends StatelessWidget {
  const HomeNeedsSection({super.key, required this.role});

  final UserRole role;

  static const _cards = [
    ('المكيفات', 'assets/images/home/Air_conditioners.jpg', 'air_conditioning'),
    ('الإضاءة', 'assets/images/home/led.jpeg', 'electrical'),
    ('السباكة', 'assets/images/home/plumber.jpg', 'plumbing'),
    ('الترميم والعزل', 'assets/images/home/Restoration.jpg', 'renovation'),
    ('النظافة والتعطير', 'assets/images/home/cleaner.jpg', 'cleaning'),
    //  ('فرش المساجد', 'assets/images/home/need_carpet.png', 'carpets'),
    //  ('سقيا الماء', 'assets/images/home/need_water.png', 'water'),
    //  ('الصوتيات', '', 'audio'),
    //  ('الأبواب والنوافذ', '', 'doors_windows'),

    //  ('المرافق الخارجية', '', 'outdoor'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PublicNeedsCubit(PublicNeedsRepository(context.read<ApiClient>()))
            ..loadNeeds(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'احتياجات ذات أولوية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: KhademColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            BlocBuilder<PublicNeedsCubit, PublicNeedsState>(
              builder: (context, state) {
                if (state.status == PublicNeedsStatus.initial ||
                    state.status == PublicNeedsStatus.loading) {
                  return const SizedBox(
                    height: 130,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: KhademColors.primary,
                      ),
                    ),
                  );
                }

                if (state.status == PublicNeedsStatus.failure) {
                  return Center(
                    child: Column(
                      children: [
                        const Text('تعذر تحميل الاحتياجات'),
                        TextButton.icon(
                          onPressed: () =>
                              context.read<PublicNeedsCubit>().loadNeeds(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }

                final cards = _cards.where((card) {
                  return PublicNeedCategoryMapper.priorityCount(
                        state.needs,
                        card.$3,
                      ) >
                      0;
                }).toList();

                cards.sort((a, b) {
                  final first = PublicNeedCategoryMapper.priorityCount(
                    state.needs,
                    a.$3,
                  );

                  final second = PublicNeedCategoryMapper.priorityCount(
                    state.needs,
                    b.$3,
                  );

                  return second.compareTo(first);
                });

                if (cards.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'لا توجد احتياجات ذات أولوية '
                        'ضمن الأقسام المرتبطة حاليًا',
                      ),
                    ),
                  );
                }

                return SizedBox(
                  height: 154,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(top: 2, bottom: 7),
                    itemCount: cards.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      final categoryId = card.$3;

                      final progress = PublicNeedCategoryMapper.progress(
                        state.needs,
                        categoryId,
                      );

                      final priorityCount =
                          PublicNeedCategoryMapper.priorityCount(
                            state.needs,
                            categoryId,
                          );

                      final items = NeedCategories.all
                          .where((c) => c.id == categoryId)
                          .expand((c) => c.items)
                          .map((item) => item.name)
                          .toList();

                      return SizedBox(
                        width: 145,
                        child: HomeNeedCard(
                          title: card.$1,
                          image: card.$2,
                          progress: progress,
                          priorityCount: priorityCount,
                          openBuilder: (_) => NeedDetailsScreen(
                            title: card.$1,
                            categoryId: categoryId,
                            items: items,
                            role: role,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
