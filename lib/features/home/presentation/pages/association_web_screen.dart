import 'package:flutter/material.dart';

import '../association_links.dart';
import '../widgets/association_logo.dart';

class AssociationWebScreen extends StatelessWidget {
  const AssociationWebScreen({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.url,
  });

  final String title;
  final String actionLabel;
  final Uri url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AssociationLogo(height: 104),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => AssociationLinks.open(context, url),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(actionLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
