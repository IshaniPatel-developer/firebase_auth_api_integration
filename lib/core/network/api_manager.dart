import 'package:dio/dio.dart';
import '../error/exceptions.dart';

/// **ApiManager** — a global, feature-agnostic HTTP manager.
///
/// Lives in `core/network/` so every feature in the app can use it.
/// It is completely unaware of any model, entity, or business rule.
///
/// Responsibilities:
///   - Execute GET / POST / PUT / PATCH / DELETE requests.
///   - Return raw [dynamic] data so callers own deserialization.
///   - Throw [ServerException] with a human-readable message on every error.
///
/// The underlying [Dio] instance is injected (from [ApiClient]) so the
/// interceptors (Auth, Logging, Error-mapping) are always applied.
///
/// Usage example (inside any data-source):
/// ```dart
/// final data = await apiManager.get('/posts');
/// final json = await apiManager.post('/posts', body: {'title': 'Hi'});
/// ```
class ApiManager {
  final Dio _dio;

  const ApiManager({required Dio dio}) : _dio = dio;

  // ────────────────────────────────────────────────────────────────────────────
  // GET
  // ────────────────────────────────────────────────────────────────────────────

  /// Sends a GET request to [endpoint].
  ///
  /// [queryParams] are appended as query-string parameters.
  /// Returns the raw response body (`response.data`).
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
      );
      _assertSuccess(response);
      return response.data;
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'GET $endpoint failed.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // POST
  // ────────────────────────────────────────────────────────────────────────────

  /// Sends a POST request to [endpoint] with an optional [body].
  ///
  /// Returns the raw response body.
  Future<dynamic> post(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: body,
        queryParameters: queryParams,
      );
      _assertSuccess(response);
      return response.data;
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'POST $endpoint failed.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // PUT
  // ────────────────────────────────────────────────────────────────────────────

  /// Sends a PUT request to [endpoint] with an optional [body].
  ///
  /// Returns the raw response body.
  Future<dynamic> put(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: body,
        queryParameters: queryParams,
      );
      _assertSuccess(response);
      return response.data;
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'PUT $endpoint failed.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // PATCH
  // ────────────────────────────────────────────────────────────────────────────

  /// Sends a PATCH request to [endpoint] with an optional [body].
  ///
  /// Returns the raw response body.
  Future<dynamic> patch(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: body,
        queryParameters: queryParams,
      );
      _assertSuccess(response);
      return response.data;
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'PATCH $endpoint failed.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // DELETE
  // ────────────────────────────────────────────────────────────────────────────

  /// Sends a DELETE request to [endpoint].
  ///
  /// Returns the raw response body (often empty / `{}`).
  Future<dynamic> delete(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: body,
        queryParameters: queryParams,
      );
      _assertSuccess(response);
      return response.data;
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'DELETE $endpoint failed.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Private helpers
  // ────────────────────────────────────────────────────────────────────────────

  /// Verifies the response status is in the 2xx success range.
  /// Throws [ServerException] otherwise.
  void _assertSuccess(Response response) {
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw ServerException(
        'Unexpected status $status for ${response.requestOptions.uri}.',
      );
    }
  }
}
