import '../../../../core/diagnostics/app_diagnostics.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../../mosques/domain/entities/mosque.dart';
import '../../data/models/inventory_submission_model.dart';
import '../../domain/entities/inventory_draft.dart';
import '../../domain/policies/inventory_photo_policy.dart';

import '../cubit/inventory_cubit.dart';
import '../widgets/inventory_photo_grid.dart';
import '../widgets/inventory_submission_success.dart';
import 'inventory_history_screen.dart';

class InventoryReviewScreen extends StatefulWidget {
  const InventoryReviewScreen({
    super.key,
    required this.draft,
    required this.mosque,
    required this.entries,
    required this.onConfirm,
  });

  final InventoryDraft draft;
  final Mosque mosque;
  final List<InventoryEntry> entries;

  final Future<InventorySubmissionResult> Function() onConfirm;

  @override
  State<InventoryReviewScreen> createState() => _InventoryReviewScreenState();
}

class _InventoryReviewScreenState extends State<InventoryReviewScreen> {
  static const _brown = KhademColors.darkBrown;
  static const _background = KhademColors.cream;

  bool _isSubmitting = false;
  bool _submissionFailed = false;

  String? _submitError;

  InventorySubmissionResult? _result;

  InventoryDraft get draft => widget.draft;

  List<InventoryEntry> get entries => widget.entries;

  int get totalPhotos =>
      entries.fold<int>(0, (sum, entry) => sum + entry.photos.length);

  String? get _photoError => InventoryPhotoPolicy.validateForSubmission(
    entries.map((entry) => entry.photos.length),
  );

  bool get _canSubmit =>
      !_isSubmitting &&
      !_submissionFailed &&
      _photoError == null &&
      _result == null;

  void _openHistory() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InventoryHistoryScreen(initialMosque: widget.mosque),
      ),
    );
  }

  Future<void> _confirmSubmission() async {
    if (!_canSubmit) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final result = await widget.onConfirm();

      if (!mounted) return;

      setState(() {
        _result = result;
      });
    } on FormatException catch (error) {
      if (!mounted) return;

      setState(() {
        _submitError = error.message;
        _submissionFailed = true;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        _submissionFailed = true;

        if (error.response?.statusCode == 401) {
          _submitError = 'انتهت جلسة الدخول. يرجى تسجيل الدخول مجددًا.';
        } else if (error.response?.statusCode == 403) {
          _submitError = 'ليس لديك صلاحية إرسال هذا التوثيق.';
        } else if (error.response?.statusCode == 409) {
          _submitError = 'يوجد توثيق مطابق. راجع سجل توثيقاتي.';
        } else if (error.response?.statusCode == 422) {
          final data = error.response?.data;
          final message = data is Map ? data['message'] : null;
          _submitError = message is String && message.trim().isNotEmpty
              ? message.trim()
              : 'راجع بيانات التوثيق والصور قبل إعادة الإرسال.';
        } else {
          _submitError =
              'تعذر تأكيد إرسال التوثيق. '
              'يرجى التحقق من سجل التوثيقات قبل إعادة الإرسال.';
        }
      });
    } catch (error) {
      logHandledError('Send inventory', error);
      if (!mounted) return;

      setState(() {
        _submissionFailed = true;
        _submitError =
            'تعذر تأكيد عملية التوثيق. '
            'يرجى مراجعة الإدارة قبل إعادة الإرسال.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;

    return PopScope(
      canPop: !_isSubmitting && result == null,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: Text(result == null ? 'مراجعة التوثيق' : 'توثيق الموجودات'),
          automaticallyImplyLeading: !_isSubmitting && result == null,
          centerTitle: true,
          backgroundColor: _background,
          foregroundColor: _brown,
        ),
        body: SafeArea(
          child: result != null
              ? InventorySubmissionSuccess(
                  result: result,
                  onViewHistory: _openHistory,
                  onDone: () => Navigator.of(context).pop(result),
                )
              : _buildReview(),
        ),
      ),
    );
  }

  Widget _buildReview() {
    final photoError = _photoError;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _section('بيانات المسجد والمشرف', [
          Text('المسجد: ${widget.mosque.name}'),
          Text('المشرف: ${draft.supervisorName}'),
          Text('الجوال: ${draft.supervisorPhone}'),
        ]),
        const SizedBox(height: 14),

        _section('ملخص الموجودات', [
          Row(
            children: [
              _stat('الإجمالي', draft.totalQuantity, _brown),
              _stat('السليم', draft.healthyQuantity, const Color(0xFF27864A)),
              _stat('التالف', draft.damagedQuantity, Colors.red),
            ],
          ),
          const Divider(),
          Text('عدد العناصر: ${draft.items.length}'),
          Text('إجمالي الصور: $totalPhotos'),
        ]),

        const SizedBox(height: 14),

        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _section(entry.item.title, [
              Text(
                'القسم: ${entry.item.categoryName}',
                style: const TextStyle(
                  color: Color(0xFF8A7868),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Divider(),
              Text('الإجمالي: ${entry.item.qtyTotal}'),
              Text('السليم: ${entry.item.qtyHealthy}'),
              Text('التالف: ${entry.item.qtyDamaged}'),

              if (entry.item.notes.trim().isNotEmpty)
                Text('الملاحظات: ${entry.item.notes}'),

              if (entry.photos.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'صور التوثيق (${entry.photos.length})',
                  style: const TextStyle(
                    color: _brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                InventoryPhotoGrid(photos: entry.photos),
              ],
            ]),
          ),

        const SizedBox(height: 16),

        if (photoError != null) _warningCard(photoError),

        if (_submitError != null) ...[
          const SizedBox(height: 12),
          _warningCard(_submitError!),
          OutlinedButton.icon(
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
            label: const Text('مراجعة سجل توثيقاتي'),
          ),
        ],

        const SizedBox(height: 16),

        ElevatedButton.icon(
          onPressed: _canSubmit ? _confirmSubmission : null,
          icon: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(
            _isSubmitting ? 'جارٍ إرسال التوثيق...' : 'إرسال التوثيق',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _brown,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),

        const SizedBox(height: 8),

        OutlinedButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('العودة للتعديل'),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _warningCard(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0DC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7BC78)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF996019)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF80501A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String title, int value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D9C3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _brown,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          for (final child in children)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
        ],
      ),
    );
  }
}
