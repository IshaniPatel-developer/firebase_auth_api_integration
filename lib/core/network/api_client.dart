import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../error/exceptions.dart';

/// A production-ready Dio wrapper with three interceptors:
///
/// 1. **LoggingInterceptor**  — logs every request, response and error.
/// 2. **AuthInterceptor**     — injects an Authorization header when a token
///                              is available (ready for future token-based auth).
/// 3. **ErrorInterceptor**    — maps Dio errors to domain [ServerException]s
///                              so callers never deal with raw Dio exceptions.
class ApiClient {
  ApiClient._();

  static Dio? _instance;

  /// Returns the singleton [Dio] instance, creating it on first call.
  static Dio get instance {
    _instance ??= _buildDio();
    return _instance!;
  }

  // ---------------------------------------------------------------------------
  // Builder
  // ---------------------------------------------------------------------------

  static Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: Duration(milliseconds: AppConstants.connectTimeoutMs),
        receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeoutMs),
        sendTimeout:    Duration(milliseconds: AppConstants.sendTimeoutMs),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
          'User-Agent':   'FirebaseAuth_api_integration/1.0',
        },
      ),
    );

    // Order matters — interceptors run in insertion order for requests,
    // and in reverse order for responses/errors.
    dio.interceptors
      ..add(_AuthInterceptor())
      ..add(_LoggingInterceptor())
      ..add(_ErrorInterceptor());

    return dio;
  }

  // ---------------------------------------------------------------------------
  // Optional: allow replacing the singleton in tests.
  // ---------------------------------------------------------------------------

  /// Override the shared instance (useful in unit tests).
  static void setTestInstance(Dio testDio) => _instance = testDio;

  /// Reset to the real instance after a test.
  static void resetInstance() => _instance = null;
}

// =============================================================================
// Interceptor 1 – Auth
// =============================================================================

/// Adds an [Authorization] header to every outgoing request.
///
/// Currently it's a stub — swap [_getToken] with your real token-fetching
/// logic (e.g. SharedPreferences, Firebase ID token, etc.).
class _AuthInterceptor extends Interceptor {
  Future<String?> _getToken() async {
    // TODO: replace with your actual token retrieval logic.
    // e.g. return await FirebaseAuth.instance.currentUser?.getIdToken();
    return null;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

// =============================================================================
// Interceptor 2 – Logging
// =============================================================================

/// Pretty-prints every request, response and error to the console.
/// Disable or strip this interceptor in production builds if desired.
class _LoggingInterceptor extends Interceptor {
  static const _separator =
      '────────────────────────────────────────────────────────────';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('\n$_separator'
        '\n🚀  REQUEST ▶ ${options.method.toUpperCase()} ${options.uri}'
        '\n   Headers : ${options.headers}'
        '\n   Body    : ${options.data}'
        '\n$_separator');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ignore: avoid_print
    print('\n$_separator'
        '\n✅  RESPONSE ◀ ${response.statusCode} ${response.requestOptions.uri}'
        '\n   Data    : ${response.data}'
        '\n$_separator');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('\n$_separator'
        '\n❌  ERROR ✖ ${err.type} ${err.requestOptions.uri}'
        '\n   Message : ${err.message}'
        '\n   Response: ${err.response?.data}'
        '\n$_separator');
    handler.next(err);
  }
}

// =============================================================================
// Interceptor 3 – Error Mapping
// =============================================================================

/// Converts raw [DioException]s into meaningful [ServerException]s so that
/// the rest of the clean-architecture layers never see Dio-specific types.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = _mapError(err);
    // Reject with a ServerException wrapped inside a DioException so that
    // callers can still use Dio's error-handling flow if they wish,
    // OR re-throw as ServerException in the data-source layer.
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response:       err.response,
        type:           err.type,
        error:          ServerException(message),
        message:        message,
      ),
    );
  }

  String _mapError(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.sendTimeout:
        return 'Request timed out while sending data.';
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond.';
      case DioExceptionType.badResponse:
        return _mapStatusCode(err.response?.statusCode);
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return err.message ?? 'An unexpected error occurred.';
    }
  }

  String _mapStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400: return 'Bad request (400).';
      case 401: return 'Unauthorized (401). Please log in again.';
      case 403: return 'Forbidden (403). You don\'t have permission.';
      case 404: return 'Resource not found (404).';
      case 408: return 'Request timeout (408).';
      case 422: return 'Unprocessable entity (422). Validation failed.';
      case 500: return 'Internal server error (500). Try again later.';
      case 502: return 'Bad gateway (502). Try again later.';
      case 503: return 'Service unavailable (503). Try again later.';
      default:  return 'Server error (${statusCode ?? 'unknown'}).';
    }
  }
}
