import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class ActiveNeedsSummary extends StatefulWidget {
  const ActiveNeedsSummary({super.key, required this.itemCounts});

  final Map<String, int> itemCounts;

  @override
  State<ActiveNeedsSummary> createState() => _ActiveNeedsSummaryState();
}

class _ActiveNeedsSummaryState extends State<ActiveNeedsSummary> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.summarize_outlined,
                color: KhademColors.primary,
              ),
              title: const Text(
                'ملخص الأعطال النشطة',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: KhademColors.ink,
                ),
              ),
              trailing: Icon(
                _isExpanded
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_up,
              ),
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
            ),
            if (_isExpanded)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: widget.itemCounts.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('لا توجد أعطال نشطة حاليًا'),
                      )
                    : ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        children: [
                          for (final entry in widget.itemCounts.entries)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                textDirection: TextDirection.rtl,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  Text(
                                    '${entry.value} مسجد',
                                    style: const TextStyle(
                                      color: KhademColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
