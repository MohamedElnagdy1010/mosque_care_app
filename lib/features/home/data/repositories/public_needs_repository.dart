import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_auth_mode.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/public_need.dart';
import '../models/public_need_model.dart';

class PublicNeedsRepository {
  const PublicNeedsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<PublicNeed>> getAllNeeds() async {
    final needs = <PublicNeed>[];
    final existingIds = <int>{};

    int page = 1;

    const perPage = 20;

    while (true) {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        ApiEndpoints.needs,
        queryParameters: {'page': page, 'per_page': perPage, 'lang': 'ar'},
        options: Options(extra: {'authMode': ApiAuthMode.none}),
      );

      final data = response.data;

      if (data == null || data['items'] is! List) {
        throw const FormatException('استجابة الاحتياجات غير صالحة.');
      }

      final currentPage = int.tryParse(data['page'].toString());

      final totalPages = int.tryParse(data['total_pages'].toString());

      if (currentPage != page || totalPages == null || totalPages < 0) {
        throw const FormatException('بيانات صفحات الاحتياجات غير صالحة.');
      }

      final rawItems = data['items'] as List;

      if (rawItems.isEmpty && page < totalPages) {
        throw const FormatException('تعذر تحميل جميع صفحات الاحتياجات.');
      }

      for (final item in rawItems) {
        if (item is! Map) {
          throw const FormatException('بيانات الاحتياج غير صالحة.');
        }

        final need = PublicNeedModel.fromJson(Map<String, dynamic>.from(item));

        if (existingIds.add(need.id)) {
          needs.add(need);
        }
      }

      if (page >= totalPages) {
        break;
      }

      page++;
    }

    return List<PublicNeed>.unmodifiable(needs);
  }
}
