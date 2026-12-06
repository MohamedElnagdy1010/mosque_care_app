import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/presentation/models/user_role.dart';

import '../cubit/mosques/mosques_cubit.dart';
import '../cubit/mosques/mosques_state.dart';
import '../widgets/mosque_card.dart';
import '../widgets/mosque_search_bar.dart';

import '../widgets/mosques_list_skeleton.dart';
import 'mosque_details_route.dart';

class MosquesScreen extends StatefulWidget {
  const MosquesScreen({
    super.key,
    required this.role,
    this.selectionMode = false,
  });

  final UserRole role;
  final bool selectionMode;

  @override
  State<MosquesScreen> createState() => _MosquesScreenState();
}

class _MosquesScreenState extends State<MosquesScreen> {
  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  Timer? _debounce;

  String _search = '';
  String _status = 'all';
  String _sort = 'newest';

  void _reload() {
    context.read<MosquesCubit>().loadMosques(
      search: _search,
      status: _status,
      sort: _sort,
    );
  }

  void _onSearchChanged(String value) {
    _search = value.trim();

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _reload();
    });
  }

  void _changeStatus(String value) {
    if (_status == value) return;

    _debounce?.cancel();

    setState(() => _status = value);
    _reload();
  }

  void _changeSort(String value) {
    if (_sort == value) return;

    _debounce?.cancel();

    setState(() => _sort = value);
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KhademColors.background,
      appBar: AppBar(
        title: Text(widget.selectionMode ? 'اختيار المسجد' : 'دليل المساجد'),
        centerTitle: true,
        backgroundColor: KhademColors.background,
        foregroundColor: _ink,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MosqueSearchBar(onChanged: _onSearchChanged),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _statusChip('all', 'جميع المساجد'),
                  const SizedBox(width: 8),
                  _statusChip('under_review', 'تحتاج صيانة'),
                  const SizedBox(width: 8),
                  _statusChip('in_progress', 'قيد التنفيذ'),
                  const SizedBox(width: 8),
                  _statusChip('completed', 'مكتملة'),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.sort_rounded, color: _ink),
                const SizedBox(width: 8),
                const Text('ترتيب حسب', style: TextStyle(color: _ink)),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<String>(
                    value: _sort,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),

                    items: [
                      const DropdownMenuItem(
                        value: 'newest',
                        child: Text('الأحدث'),
                      ),
                      const DropdownMenuItem(
                        value: 'name_asc',
                        child: Text('الاسم: أ - ي'),
                      ),
                      const DropdownMenuItem(
                        value: 'name_desc',
                        child: Text('الاسم: ي - أ'),
                      ),
                      const DropdownMenuItem(
                        value: 'most_needy',
                        child: Text('الأكثر احتياجًا'),
                      ),
                    ],

                    onChanged: (value) {
                      if (value != null) _changeSort(value);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Expanded(
              child: BlocBuilder<MosquesCubit, MosquesState>(
                builder: (context, state) {
                  if (state is MosquesInitial || state is MosquesLoading) {
                    return const MosquesListSkeleton();
                  }

                  if (state is MosquesError) {
                    return _message(state.message, onRetry: _reload);
                  }

                  if (state is! MosquesLoaded) {
                    return const SizedBox.shrink();
                  }

                  if (state.mosques.isEmpty) {
                    return _message(
                      'لا توجد مساجد مطابقة للبحث أو الفلاتر.',
                      onRetry: _reload,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<MosquesCubit>().refresh(),
                    child: ListView.separated(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: state.mosques.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == state.mosques.length) {
                          return Center(
                            child: state.loadingMore
                                ? const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  )
                                : TextButton.icon(
                                    onPressed: () =>
                                        context.read<MosquesCubit>().loadMore(),
                                    icon: Icon(
                                      state.loadMoreError
                                          ? Icons.refresh
                                          : Icons.expand_more,
                                    ),
                                    label: Text(
                                      state.loadMoreError
                                          ? 'فشل التحميل، حاول مرة أخرى'
                                          : 'تحميل المزيد',
                                    ),
                                  ),
                          );
                        }

                        final mosque = state.mosques[index];

                        return MosqueCard(
                          name: mosque.name,
                          neighborhood: mosque.neighborhood,
                          imageUrl: mosque.imageUrl,
                          serviceStatus: mosque.serviceStatus,
                          openNeedsCount: mosque.openNeedsCount,
                          mosqueType: mosque.mosqueType,
                          showOperationalDetails: true,

                          onTap: () {
                            if (widget.selectionMode) {
                              Navigator.of(context).pop(mosque);
                              return;
                            }

                            Navigator.of(context).push(
                              mosqueDetailsRoute(
                                mosqueId: mosque.id,
                                role: widget.role,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String value, String label) {
    final selected = _status == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: _gold.withValues(alpha: 0.22),
      labelStyle: TextStyle(
        color: _ink,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(color: selected ? _gold : KhademColors.outline),
      onSelected: (_) => _changeStatus(value),
    );
  }

  Widget _message(String text, {required VoidCallback onRetry}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.mosque_outlined, color: _gold, size: 48),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
