import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  static const List<IconData> icons = [
    Icons.home_outlined,
    Icons.mosque_outlined,
    Icons.volunteer_activism_outlined,
    Icons.article_outlined,
    Icons.menu_rounded,
  ];

  static const List<String> labels = [
    'الرئيسية',
    'المساجد',
    'تبرع',
    'الأخبار',
    'المزيد',
  ];

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return SafeArea(
      top: false,
      child: Material(
        color: Colors.white,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: KhademColors.outline)),
          ),
          child: Row(
            children: List.generate(labels.length, (index) {
              final isSelected = currentIndex == index;
              final isDonation = index == 2;

              return Expanded(
                child: Semantics(
                  selected: isSelected,
                  button: true,
                  child: InkWell(
                    onTap: () => onItemSelected(index),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: duration,
                            curve: Curves.easeOut,
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDonation
                                  ? KhademColors.accent
                                  : isSelected
                                  ? KhademColors.mint
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icons[index],
                              size: 25,
                              color: isDonation
                                  ? KhademColors.ink
                                  : KhademColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[index],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? KhademColors.primary
                                  : KhademColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
