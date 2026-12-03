import 'package:dio/dio.dart';

import '../../../../core/network/api_auth_mode.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/inventory_page.dart';
import '../../domain/entities/inventory_record.dart';
import '../models/inventory_record_model.dart';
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

  Future<InventoryPage> getMyInventory({
    int page = 1,
    int perPage = 20,
    int? mosqueId,
  }) async {
    RangeError.checkValueInInterval(perPage, 1, 100, 'perPage');
    if (page < 1) throw ArgumentError.value(page, 'page', 'Must be positive');
    if (mosqueId != null && mosqueId <= 0) {
      throw ArgumentError.value(mosqueId, 'mosqueId', 'Must be positive');
    }

    final json = await _get(
      ApiEndpoints.inventory,
      query: {'page': page, 'per_page': perPage, 'mosque_id': ?mosqueId},
    );
    final result = InventoryRecordModel.parsePage(json, perPage: perPage);
    if (result.page != page) {
      throw const FormatException('رقم الصفحة المسترجعة غير مطابق.');
    }
    if (mosqueId != null &&
        result.items.any((item) => item.mosqueId != mosqueId)) {
      throw const FormatException(
        'التوثيقات المسترجعة لا تطابق المسجد المختار.',
      );
    }
    return result;
  }

  Future<InventoryRecord> getInventoryDetails(int id) async {
    if (id <= 0) throw ArgumentError.value(id, 'id', 'Must be positive');

    final json = await _get('${ApiEndpoints.inventory}/$id');
    final detail = json['item'];
    final record = InventoryRecordModel.parseRecord(
      detail is Map<String, dynamic> ? detail : json,
    );
    if (record.id != id) {
      throw const FormatException('رقم التوثيق المسترجع غير مطابق.');
    }
    return record;
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic> query = const {},
  }) async {
    final response = await _apiClient.dio.get<dynamic>(
      path,
      queryParameters: {'lang': 'ar', ...query},
      options: Options(extra: {'authMode': ApiAuthMode.required}),
    );
    final data = response.data;
    if (response.statusCode != 200 || data is! Map<String, dynamic>) {
      throw const FormatException('استجابة سجل التوثيقات غير صالحة.');
    }
    return data;
  }
}
