abstract final class AppConfig {
  // Replace with the base URL from the lecturer's API documentation.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mobile-api.dimasfrmnsyh.my.id/api/v1',
  );
}
