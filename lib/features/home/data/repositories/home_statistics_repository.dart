import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_auth_mode.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/home_statistics_model.dart';

class HomeStatisticsRepository {
  const HomeStatisticsRepository(this._apiClient, {this.isVisitor = false});

  final ApiClient _apiClient;

  // Retained temporarily for backward compatibility.
  final bool isVisitor;

  Future<HomeStatisticsModel> getStatistics() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.statistics,
      queryParameters: {'lang': 'ar'},
      options: Options(extra: {'authMode': ApiAuthMode.none}),
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('رد الإحصائيات فارغ.');
    }

    return HomeStatisticsModel.fromJson(data);
  }
}
