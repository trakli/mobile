import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/core/error/error_handler.dart';
import 'package:trakli/data/datasources/billing/dto/billing_status_dto.dart';
import 'package:trakli/data/datasources/core/api_response.dart';

abstract class BillingRemoteDataSource {
  Future<BillingStatusDto> getStatus();

  Future<String> createCheckout({
    required String plan,
    required String region,
  });

  Future<String> createPortal();
}

@Injectable(as: BillingRemoteDataSource)
class BillingRemoteDataSourceImpl implements BillingRemoteDataSource {
  BillingRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<BillingStatusDto> getStatus() {
    return ErrorHandler.handleApiCall(() async {
      final response = await _dio.get('cloud/billing/status');
      final apiResponse = ApiResponse.fromJson(response.data);
      return BillingStatusDto.fromJson(apiResponse.data);
    });
  }

  @override
  Future<String> createCheckout({
    required String plan,
    required String region,
  }) {
    return ErrorHandler.handleApiCall(() async {
      final response = await _dio.post(
        'cloud/billing/checkout',
        data: {'plan': plan, 'region': region},
      );
      return ApiResponse.fromJson(response.data).data['url'] as String;
    });
  }

  @override
  Future<String> createPortal() {
    return ErrorHandler.handleApiCall(() async {
      final response = await _dio.post('cloud/billing/portal');
      return ApiResponse.fromJson(response.data).data['url'] as String;
    });
  }
}
