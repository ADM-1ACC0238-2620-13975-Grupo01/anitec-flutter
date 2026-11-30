// Converts API-relative animal photo paths into absolute URLs without rewriting already hosted media.

/// The server root behind an API base URL: `http://host:5191/api/v1/` gives `http://host:5191/`.
String serverRootOf(String apiBaseUrl) =>
    apiBaseUrl.replaceFirst(RegExp(r'/api/v\d+/?$'), '/');

/// Full URL of a photo whose [path] the API gave relative to the server root (`/uploads/animals/x.jpg`).
/// Absolute `http` and `https` addresses are returned as they are; a blank or missing path gives null so
/// the screen shows its placeholder.
String? resolveMediaUrl(String? path, String apiBaseUrl) {
  if (path == null || path.trim().isEmpty) return null;
  final value = path.trim();
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  final root = serverRootOf(apiBaseUrl).replaceFirst(RegExp(r'/+$'), '');
  return '$root/${value.replaceFirst(RegExp(r'^/+'), '')}';
}
