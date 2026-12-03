import 'package:flutter/material.dart';

import '../association_links.dart';
import 'home_news_card.dart';

class HomeNewsSection extends StatelessWidget {
  const HomeNewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: HomeNewsCard(
        title: 'أخبار الجمعية',
        description: 'تابع مشاريع العناية والصيانة في مساجد المحافظة',
        image: 'assets/images/home/news_ac.png',
        onTap: () => AssociationLinks.open(context, AssociationLinks.news),
      ),
    );
  }
}
