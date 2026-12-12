import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/result.dart';

/// DELETE requests on this API return the updated entity in the response body.
/// [BaseApi.apiDelete] discards that body, so these endpoints parse it here.
Future<Result<T>> apiDeleteWithData<T>(
  Dio dio,
  String path, {
  required T Function(dynamic json) fromJson,
  String? dataKey,
}) async {
  try {
    final response = await dio.delete(path);
    dynamic data = response.data;
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    if (dataKey != null && data is Map) {
      data = data[dataKey];
    }
    return Result.success(fromJson(data));
  } on DioException catch (e) {
    return Result.failure(e.toApiException());
  } catch (_) {
    return Result.failure(
      ApiException(
        code: ErrorCodes.malformedJson,
        message: 'Unable to parse server response',
      ),
    );
  }
}
