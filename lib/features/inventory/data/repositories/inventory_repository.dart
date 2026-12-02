import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

import '../models/inventory_submission_model.dart';

class InventoryRepository {
  const InventoryRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<InventorySubmissionResult> submitInventory(
    InventorySubmissionModel submission,
  ) async {
    final payload = submission.toJson();

    final response = await _apiClient.dio.post(
      ApiEndpoints.inventory,
      queryParameters: {'lang': 'ar'},
      data: payload,
      options: Options(
        contentType: Headers.jsonContentType,
        extra: {'requiresAuth': true},
      ),
    );

    if (response.statusCode != 201) {
      throw StateError('لم يتم تأكيد إنشاء توثيق الموجودات.');
    }

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('استجابة توثيق الموجودات غير صالحة.');
    }

    final result = InventorySubmissionResult.fromJson(data);

    if (result.count != submission.draft.items.length) {
      throw const FormatException(
        'عدد الموجودات المؤكدة لا يطابق العدد المرسل. '
        'يرجى مراجعة سجل التوثيقات قبل إعادة الإرسال.',
      );
    }

    return result;
  }
}
