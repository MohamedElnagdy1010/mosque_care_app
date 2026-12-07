import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';
import '../../../../core/network/api_client.dart';
import '../../../requests/data/repositories/request_repository.dart';
import '../../../requests/domain/entities/request_summary.dart';
import '../../../requests/presentation/pages/request_details_screen.dart';
import '../../../requests/presentation/widgets/my_request_card.dart';

class MosqueRecentRequestsCard extends StatefulWidget {
  const MosqueRecentRequestsCard({super.key, required this.mosqueId});

  final int mosqueId;

  @override
  State<MosqueRecentRequestsCard> createState() =>
      _MosqueRecentRequestsCardState();
}

class _MosqueRecentRequestsCardState extends State<MosqueRecentRequestsCard> {
  late Future<List<RequestSummary>> _requests;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    _requests = _load();
  }

  @override
  void didUpdateWidget(MosqueRecentRequestsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mosqueId != oldWidget.mosqueId) _requests = _load();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<List<RequestSummary>> _load() async {
    _cancelToken?.cancel();
    final cancelToken = _cancelToken = CancelToken();
    try {
      return await RequestRepository(context.read<ApiClient>())
          .getRecentRequestsForMosque(widget.mosqueId);
    } catch (error) {
      if (!cancelToken.isCancelled) {
        logHandledError('Load requests for mosque', error);
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'أحدث طلباتي لهذا المسجد',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        FutureBuilder(
          future: _requests,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(() => _requests = _load()),
                child: const Text('تعذر تحميل الطلبات. إعادة المحاولة'),
              );
            }

            final requests = snapshot.requireData;
            if (requests.isEmpty) {
              return const Text('لا توجد طلبات لك لهذا المسجد.');
            }
            return Column(
              spacing: 8,
              children: [
                for (final request in requests)
                  MyRequestCard(
                    request: request,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            RequestDetailsScreen(requestId: request.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
