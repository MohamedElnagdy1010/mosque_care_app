import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AssociationLinks {
  const AssociationLinks._();

  static final website = Uri.https('masajidmuzahimiyah.org.sa', '/');
  static final donation = Uri.https('store.masajidmuzahimiyah.org.sa', '/');
  static final news = website.resolve('news/');
  static final contact = website.resolve('contactus/');

  static Uri? get privacyPolicy {
    const url = String.fromEnvironment('KHADEM_PRIVACY_POLICY_URL');
    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  static Future<void> open(BuildContext context, Uri url) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Report launch failures consistently across platforms.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح الرابط. حاول مرة أخرى.')),
    );
  }
}
