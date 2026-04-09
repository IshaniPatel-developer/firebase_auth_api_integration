/// Central place for all app-wide constants.
/// Never hard-code a URL anywhere else — always reference this file.
class AppConstants {
  AppConstants._(); // prevent instantiation

  // ---------------------------------------------------------------------------
  // Network
  // ---------------------------------------------------------------------------

  /// Base URL for the JSONPlaceholder REST API.
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Default timeout durations (milliseconds).
  static const int connectTimeoutMs = 15000; // 15 s
  static const int receiveTimeoutMs = 15000; // 15 s
  static const int sendTimeoutMs    = 15000; // 15 s

  // ---------------------------------------------------------------------------
  // Post API endpoints  (relative to [baseUrl])
  // ---------------------------------------------------------------------------

  static const String postsEndpoint = '/posts';
  static String postByIdEndpoint(int id) => '/posts/$id';
}
