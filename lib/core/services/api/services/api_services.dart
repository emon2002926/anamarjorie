import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get_rx/get_rx.dart';
import 'package:http/http.dart' as http;
import '../../../constants/strings/common_strings.dart';
import '../../../constants/strings/strings_base.dart';
import '../../../util/app_log.dart';
import '../../../util/storage_service.dart';
import '../../../widgets/snakbar/custom_snackbar.dart';
import 'api_cache.dart';

class ApiServices {
  final String baseUrl;
  final http.Client _httpClient;

  /// Identifies the app. The http package otherwise sends "Dart/x.y (dart:io)",
  /// which Imunify360 bot-protection treats as automation and blocks.
  final String _userAgent;

  /// Called once when a request that carried a token gets HTTP 401
  /// (expired / revoked session). Typically: clear storage → sign-in screen.
  final FutureOr<void> Function()? onUnauthorized;

  /// True after the server could not be reached, until it answers again.
  final RxBool offline = false.obs;
  final _refreshes = <String, Future<String?>>{};
  String? _expiredAccess;

  ApiServices({
    required this.baseUrl,
    http.Client? httpClient,
    String userAgent = 'NiyogJatra/1.0.2',
    this.onUnauthorized,
  }) : _httpClient = httpClient ?? http.Client(),
       _userAgent = userAgent;

  static const Duration defaultTimeout = Duration(seconds: 15);

  Map<String, String> get _defaultHeader {
    final headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "User-Agent": _userAgent,
      // The app language (en / es): the server picks that language's backgrounds.
      "Accept-Language": StringsBase.code,
      "X-UTC-Offset-Minutes": DateTime.now().timeZoneOffset.inMinutes
          .toString(),
    };
    final token = StorageService.accessToken;
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  List<String> _mimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return ['image', 'jpeg'];
      case 'png':
        return ['image', 'png'];
      case 'webp':
        return ['image', 'webp'];
      case 'gif':
        return ['image', 'gif'];
      case 'mp4':
        return ['video', 'mp4'];
      case 'mpeg':
        return ['video', 'mpeg'];
      case 'mov':
        return ['video', 'quicktime'];
      case 'webm':
        return ['video', 'webm'];
      case 'heic':
        return ['image', 'heic'];
      case 'm4v':
        return ['video', 'x-m4v'];
      case '3gp':
        return ['video', '3gpp'];
      case 'm4a':
        return ['audio', 'mp4'];
      case 'aac':
        return ['audio', 'aac'];
      case 'mp3':
        return ['audio', 'mpeg'];
      case 'wav':
        return ['audio', 'wav'];
      default:
        return ['application', 'octet-stream'];
    }
  }

  /// With [cache], the answer is kept on this phone and returned (marked
  /// [ApiResponse.fromCache]) when the server cannot be reached later.
  Future<ApiResponse> get(
    String endpoints, {
    Map<String, String>? headers,
    bool silent = false,
    bool cache = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'GET');
    final copy = _copyKey(endpoints);
    try {
      final response = await _execute(
        endpoints: endpoints,
        silent: silent,
        request: () =>
            _httpClient.get(url, headers: {..._defaultHeader, ...?headers}),
      );
      if (cache) ApiCache.write(copy, response.data);
      return response;
    } catch (e) {
      final saved = cache && _isUnreachable(e) ? ApiCache.read(copy) : null;
      if (saved == null) rethrow;
      return ApiResponse(
        statusCode: 200,
        isSuccess: true,
        data: saved,
        fromCache: true,
      );
    }
  }

  /// No connection, or the server is down: the request itself was fine.
  static bool _isUnreachable(Object e) =>
      e is SocketException ||
      e is http.ClientException ||
      e is TimeoutException ||
      (e is HttpException && e.statusCode >= 500);

  /// Texts and pictures differ per language, so every language has its copy.
  String _copyKey(String endpoints) => '${StringsBase.code} $endpoints';

  /// Changes the copy [get] keeps of [endpoints], so it is never older than
  /// what the user just saved. Nothing happens when there is no copy.
  void updateCopy(String endpoints, Object? Function(Object data) change) {
    final key = _copyKey(endpoints);
    final data = ApiCache.read(key);
    if (data != null) ApiCache.write(key, change(data));
  }

  Future<ApiResponse> post(
    String endpoints, {
    Map<String, String>? headers,
    dynamic body,
    bool silent = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'POST', body: body);
    return _execute(
      endpoints: endpoints,
      silent: silent,
      request: () => _httpClient.post(
        url,
        headers: {..._defaultHeader, ...?headers},
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<ApiResponse> delete(
    String endpoints, {
    Map<String, String>? headers,
    dynamic body,
    bool silent = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'DELETE', body: body);
    return _execute(
      endpoints: endpoints,
      silent: silent,
      request: () => _httpClient.delete(
        url,
        headers: {..._defaultHeader, ...?headers},
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<ApiResponse> patch(
    String endpoints, {
    Map<String, String>? headers,
    dynamic body,
    bool silent = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'PATCH', body: body);
    return _execute(
      endpoints: endpoints,
      silent: silent,
      request: () => _httpClient.patch(
        url,
        headers: {..._defaultHeader, ...?headers},
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<ApiResponse> put(
    String endpoints, {
    Map<String, String>? headers,
    dynamic body,
    bool silent = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'PUT', body: body);
    return _execute(
      endpoints: endpoints,
      silent: silent,
      request: () => _httpClient.put(
        url,
        headers: {..._defaultHeader, ...?headers},
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<ApiResponse> postFormData(
    String endpoints, {
    Map<String, String>? headers,
    required Map<String, String> fields,
    File? imageFile,
    String imageFieldName = "image",
    Duration timeout = defaultTimeout,
    bool silent = false,
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'POST [form-data]', body: fields);
    return _execute(
      endpoints: endpoints,
      timeout: timeout,
      silent: silent,
      request: () async {
        final request = http.MultipartRequest('POST', url);
        request.headers.addAll({..._defaultHeader, ...?headers});
        request.fields.addAll(fields);
        if (imageFile != null) {
          final ext = imageFile.path.split('.').last;
          final mime = _mimeType(ext);
          request.files.add(
            await http.MultipartFile.fromPath(
              imageFieldName,
              imageFile.path,
              contentType: http.MediaType(mime[0], mime[1]),
            ),
          );
        }
        final streamed = await _httpClient.send(request);
        return http.Response.fromStream(streamed);
      },
    );
  }

  Future<ApiResponse> putFormData(
    String endpoints, {
    Map<String, String>? headers,
    required Map<String, String> fields,
    File? imageFile,
    String imageFieldName = "image",
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'PUT [form-data]', body: fields);
    return _execute(
      endpoints: endpoints,
      request: () async {
        final request = http.MultipartRequest('PUT', url);
        request.headers.addAll({..._defaultHeader, ...?headers});
        request.fields.addAll(fields);
        if (imageFile != null) {
          final ext = imageFile.path.split('.').last;
          final mime = _mimeType(ext);
          request.files.add(
            await http.MultipartFile.fromPath(
              imageFieldName,
              imageFile.path,
              contentType: http.MediaType(mime[0], mime[1]),
            ),
          );
        }
        final streamed = await _httpClient.send(request);
        return http.Response.fromStream(streamed);
      },
    );
  }

  Future<ApiResponse> patchFormData(
    String endpoints, {
    Map<String, String>? headers,
    required Map<String, String> fields,
    File? imageFile,
    String imageFieldName = "image",
  }) async {
    final url = Uri.parse('$baseUrl$endpoints');
    AppLog.request(endpoints, method: 'PATCH [form-data]', body: fields);
    return _execute(
      endpoints: endpoints,
      request: () async {
        final request = http.MultipartRequest('PATCH', url);
        request.headers.addAll({..._defaultHeader, ...?headers});
        request.fields.addAll(fields);
        if (imageFile != null) {
          final ext = imageFile.path.split('.').last;
          final mime = _mimeType(ext);
          request.files.add(
            await http.MultipartFile.fromPath(
              imageFieldName,
              imageFile.path,
              contentType: http.MediaType(mime[0], mime[1]),
            ),
          );
        }
        final streamed = await _httpClient.send(request);
        return http.Response.fromStream(streamed);
      },
    );
  }

  Future<void> _expire(String access) async {
    if (StorageService.accessToken != access || _expiredAccess == access) {
      return;
    }
    _expiredAccess = access;
    await onUnauthorized?.call();
  }

  Future<String?> _refresh(String access, String refresh) async {
    final response = await _httpClient
        .post(
          Uri.parse('$baseUrl/auth/token/refresh'),
          headers: {
            'Content-Type': 'application/json',
            'User-Agent': _userAgent,
          },
          body: jsonEncode({'refresh': refresh}),
        )
        .timeout(defaultTimeout);
    if (StorageService.refreshToken != refresh ||
        StorageService.accessToken != access) {
      return null;
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      await _expire(access);
      return null;
    }
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body)['data'];
    final token = data is Map ? data['access'] : null;
    if (token is! String || token.isEmpty) return null;
    await StorageService.saveToken(token);
    return token;
  }

  Future<ApiResponse> _execute({
    required String endpoints,
    required Future<http.Response> Function() request,
    bool silent = false,
    Duration timeout = defaultTimeout,
  }) async {
    final access = StorageService.accessToken;
    final refresh = StorageService.refreshToken;
    try {
      var response = await request().timeout(timeout);
      offline.value = response.statusCode >= 500;
      if (response.statusCode == 401 &&
          access != null &&
          StorageService.refreshToken == refresh) {
        if (refresh == null || refresh.isEmpty) {
          await _expire(access);
        } else {
          var token = StorageService.accessToken;
          if (token == access) {
            token = await _refreshes.putIfAbsent(
              access,
              () => _refresh(access, refresh).whenComplete(() {
                _refreshes.remove(access);
              }),
            );
          }
          if (token != null &&
              StorageService.accessToken == token &&
              StorageService.refreshToken == refresh) {
            response = await request().timeout(timeout);
            if (response.statusCode == 401) await _expire(token);
          }
        }
      }
      return _handleResponse(
        response,
        Uri.parse('$baseUrl$endpoints'),
        endpoints,
        silent: silent,
      );
    } on SocketException {
      offline.value = true;
      AppLog.error(endpoints, 'No internet connection');
      if (!silent) {
        CustomSnackBar.error(CommonStrings.get('no_internet'));
      }
      rethrow;
    } on http.ClientException catch (e) {
      offline.value = true;
      AppLog.error(endpoints, e.message);
      if (!silent) {
        CustomSnackBar.error(CommonStrings.get('network_error'));
      }
      rethrow;
    } on TimeoutException {
      offline.value = true;
      AppLog.error(endpoints, 'Request timed out');
      if (!silent) {
        CustomSnackBar.error(CommonStrings.get('timed_out'));
      }
      rethrow;
    }
  }

  ApiResponse _handleResponse(
    http.Response response,
    Uri url,
    String endpoint, {
    bool silent = false,
  }) {
    final bool isHttpSuccess =
        response.statusCode >= 200 && response.statusCode < 300;

    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
    }

    final Map<String, dynamic>? decodedMap = decoded is Map<String, dynamic>
        ? decoded
        : null;

    final bool isServerSuccess =
        decodedMap != null && decodedMap.containsKey('success')
        ? (decodedMap['success'] == true)
        : isHttpSuccess;

    final String? message = decodedMap != null
        ? (decodedMap['message'] ?? decodedMap['detail'])?.toString()
        : null;
    final String? code = decodedMap?['code']?.toString();

    final dynamic payloadData =
        decodedMap != null && decodedMap.containsKey('data')
        ? decodedMap['data']
        : decoded;

    if (isHttpSuccess && isServerSuccess) {
      AppLog.response(endpoint, decoded);

      return ApiResponse(
        statusCode: response.statusCode,
        message: message,
        data: payloadData,
        isSuccess: true,
      );
    }

    // --- Error path ---
    final String errorMessage = message ?? CommonStrings.get('something_wrong');
    AppLog.error(endpoint, response.body, statusCode: response.statusCode);
    if (!silent) CustomSnackBar.error(errorMessage);

    throw HttpException(
      message: errorMessage,
      statusCode: response.statusCode,
      uri: url,
      body: response.body,
      code: code,
    );
  }
}

/// Wrapper returned by every ApiServices method on success.
class ApiResponse {
  /// HTTP status code (2xx on success).
  final int statusCode;

  /// Whether the request was successful on both HTTP level and backend level.
  final bool isSuccess;

  /// The 'message' (or 'detail') field from the server, if present.
  final String? message;

  /// The raw payload inside the 'data' key (can be Map<String, dynamic>, List<dynamic>, or primitive).
  final dynamic data;

  /// The copy kept on this phone, because the server could not be reached.
  final bool fromCache;

  const ApiResponse({
    required this.statusCode,
    required this.isSuccess,
    this.message,
    this.data,
    this.fromCache = false,
  });

  /// Returns [data] as Map<String, dynamic> if it is an object, or null otherwise.
  Map<String, dynamic>? get asMap =>
      data is Map<String, dynamic> ? data as Map<String, dynamic> : null;

  /// Returns [data] as List<dynamic> if it is an array/list, or null otherwise.
  List<dynamic>? get asList => data is List ? data as List<dynamic> : null;

  /// Convenience: pull a key out of map data if data is a Map.
  /// e.g. response.get<String>('token') or response.get<Map<String, dynamic>>('user_info')
  T? get<T>(String key) => asMap?[key] as T?;

  @override
  String toString() =>
      'ApiResponse(statusCode: $statusCode, isSuccess: $isSuccess, '
      'message: $message, data: $data)';
}

class HttpException implements Exception {
  final String message;
  final int statusCode;
  final Uri uri;
  final String? body;
  final String? status; // ✅ e.g. "resend_activation"
  /// Machine-readable error from our API, e.g. "email_not_verified".
  /// Absent when the body is not our JSON (firewall HTML, for example).
  final String? code;

  HttpException({
    required this.message,
    required this.statusCode,
    required this.uri,
    this.body,
    this.status,
    this.code,
  });

  @override
  String toString() =>
      'HttpException(statusCode: $statusCode, uri: $uri, message: $message, body: $body)';
}
