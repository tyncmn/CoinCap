import 'dart:developer';
import 'package:coincap/core/constants/network_constants.dart';
import 'package:coincap/core/exceptions/api_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  late final Dio _dio;
  late final String _apiKey;

  ApiClient() {
    _apiKey = dotenv.env['API_KEY'] ?? '';
    _dio = _createDioInstance();
  }

  Dio get dio => _dio;

  Dio _createDioInstance() {
    final dio = Dio(
      BaseOptions(
        baseUrl: NetworkConstants.baseUrl,
        connectTimeout: Duration(
          milliseconds: NetworkConstants.connectTimeoutMs,
        ),
        receiveTimeout: Duration(
          milliseconds: NetworkConstants.receiveTimeoutMs,
        ),
        headers: NetworkConstants.defaultHeaders
          ..addEntries([
            if (_apiKey.isNotEmpty)
              MapEntry('Authorization', 'Bearer $_apiKey'),
          ]),
      ),
    );

    dio.interceptors.addAll([
      _createLogInterceptor(),
      _createErrorInterceptor(),
    ]);

    return dio;
  }

  InterceptorsWrapper _createLogInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        log('REQUEST: ${options.method} ${options.uri}');
        log('Headers: ${options.headers}');
        if (options.data != null) {
          log('Body: ${options.data}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        log('RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
        log('Data: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
        log('ERROR: ${error.message}');
        log('ERROR Response: ${error.response?.data}');
        handler.next(error);
      },
    );
  }

  InterceptorsWrapper _createErrorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout) {
          throw NetworkException(
            'Connection timeout. Please check your internet connection.',
          );
        } else if (error.type == DioExceptionType.badResponse) {
          final statusCode = error.response?.statusCode;
          switch (statusCode) {
            case 400:
              throw BadRequestException(
                'Bad request. Please check your input.',
              );
            case 401:
              throw UnauthorizedException(
                'Unauthorized. Please check your API key.',
              );
            case 403:
              throw ForbiddenException('Access forbidden.');
            case 404:
              throw NotFoundException('Resource not found.');
            case 500:
              throw ServerException('Internal server error.');
            default:
              throw ServerException('Server error: $statusCode');
          }
        } else if (error.type == DioExceptionType.cancel) {
          throw CancellationException('Request was cancelled.');
        } else {
          throw NetworkException('Network error: ${error.message}');
        }
      },
    );
  }
}
