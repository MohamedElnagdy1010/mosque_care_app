import 'package:flutter/material.dart';

import '../theme/khadem_colors.dart';

class PhotoFrame extends StatelessWidget {
  const PhotoFrame({super.key, required this.child, this.radius = 14});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: KhademColors.imageShadow,
      ),
      child: ClipRRect(borderRadius: corners, child: child),
    );
  }
}
