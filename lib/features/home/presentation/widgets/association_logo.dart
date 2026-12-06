import 'package:flutter/material.dart';

class AssociationLogo extends StatelessWidget {
  const AssociationLogo({super.key, required this.height});

  static const asset = 'assets/images/home/association_logo_clear.png';
  static const _label = 'جمعية العناية بالمساجد بمحافظة المزاحمية';

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: _label,
      errorBuilder: (context, error, stackTrace) => SizedBox(
        height: height,
        child: const Icon(Icons.mosque_outlined, semanticLabel: _label),
      ),
    );
  }
}
