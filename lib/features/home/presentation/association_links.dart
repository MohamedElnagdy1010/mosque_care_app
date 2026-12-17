import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/khadem_config.dart';
import '../../../core/diagnostics/app_diagnostics.dart';

class AssociationLinks {
  const AssociationLinks._();

  static final website = Uri.https('masajidmuzahimiyah.org.sa', '/');
  static final donation = Uri.https('store.masajidmuzahimiyah.org.sa', '/');
  static final news = website.resolve('news/');
  static final contact = website.resolve('contactus/');

  static Uri? get privacyPolicy => KhademConfig.privacyPolicy;

  static Future<void> open(BuildContext context, Uri url) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (error) {
      logHandledError('Open association link', error);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح الرابط. حاول مرة أخرى.')),
    );
  }
}
