import 'package:flutter/material.dart';

class HomeAppbar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppbar({super.key, this.onProfilePressed});

  final VoidCallback? onProfilePressed;
  static const Color darkBrown = Color(0xFF4A2A16);
  static const double _logoWidth = 95;
  static const double _profileWidth = 48;

  @override
  Size get preferredSize => const Size.fromHeight(85);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF4E2),
      elevation: 0,
      automaticallyImplyLeading: true,
      toolbarHeight: 85,
      titleSpacing: 12,
      title: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            SizedBox(
              width: (constraints.maxWidth - _logoWidth - _profileWidth)
                  .clamp(0, 104)
                  .toDouble(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 42,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'خادم',
                        style: TextStyle(
                          fontSize: 30,
                          color: darkBrown,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'منصة العناية ببيوت الله',
                      style: TextStyle(fontSize: 10, color: darkBrown),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Image.asset(
              'assets/images/home/logo.png',
              height: 80,
              width: _logoWidth,
              fit: BoxFit.contain,
            ),
            const Spacer(),
            SizedBox(
              width: _profileWidth,
              child: IconButton(
                onPressed: onProfilePressed,
                tooltip: 'حسابي',
                icon: const Icon(
                  Icons.person_outline_rounded,
                  color: darkBrown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
