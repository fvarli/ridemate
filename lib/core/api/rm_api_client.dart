// ─────────────────────────────────────────────────────────────
// RideMate — API client
//
// The only place in the application that speaks HTTP.
//
// `package:http` is imported here and nowhere else; a test enforces that.
// Feature code depends on this client, so replacing the transport — or the
// package — is a change confined to this directory rather than a search across
// the app.
//
// Deliberately not a framework. There are no interceptors, no retry policy, no
// offline queue and no request logging, because Phase 9 needs none of them and
// each would be infrastructure written before the requirement that shapes it.
// ─────────────────────────────────────────────────────────────

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/rm_api_config.dart';
import 'rm_error_code.dart';
import 'rm_failure.dart';
import 'rm_response.dart';

/// Sends requests to the RideMate backend and returns decoded responses.
///
/// Throws [RmFailure] for every failure, and nothing else: a caller never has
/// to catch a transport exception or a decoding error.
final class RmApiClient {
  /// The base URL is injected rather than read from configuration.
  ///
  /// Configuration resolves at compile time from a --dart-define, which a test
  /// cannot vary. Taking a [Uri] means the whole client is testable without
  /// every test needing a define, and it keeps validation in exactly one place
  /// — [RmApiConfig] — instead of being repeated here.
  RmApiClient({
    required http.Client transport,
    required Uri baseUrl,
    Duration timeout = defaultTimeout,
  }) : _transport = transport,
       _baseUrl = baseUrl,
       _timeout = timeout;

  /// The composition seam. The only place configuration and transport meet.
  ///
  /// [transport] defaults to a real client so `main()` never has to name one —
  /// which is what keeps `package:http` imported by this file alone. Tests
  /// pass their own, or use the unnamed constructor and skip configuration
  /// entirely.
  factory RmApiClient.fromConfig({
    http.Client? transport,
    Duration timeout = defaultTimeout,
  }) => RmApiClient(
    transport: transport ?? http.Client(),
    baseUrl: Uri.parse(RmApiConfig.baseUrl),
    timeout: timeout,
  );

  /// How long any single request may take before it is abandoned.
  ///
  /// WHY THIS HAS TO EXIST AT ALL
  ///
  /// package:http imposes none, and neither does the HttpClient beneath it —
  /// `connectionTimeout` is null by default and there is no response timeout.
  /// A backend that accepts the connection and then never answers leaves the
  /// request pending forever. That is not hypothetical: it is what a captive
  /// portal, a black-holing firewall or a hung server all look like.
  ///
  /// Without a bound, session restoration never completes, the session stays
  /// unresolved, and the router holds the startup surface — so the app shows a
  /// blank launch screen indefinitely and looks broken rather than offline.
  ///
  /// WHY TWENTY SECONDS
  ///
  /// A compromise, and worth naming as one. Shorter would fail real requests
  /// on a slow mobile connection, where a cold TLS handshake and a round trip
  /// can take a while. Longer would leave someone staring at a launch surface
  /// with nothing to act on. Twenty is long enough that a working network
  /// finishes and short enough that a broken one resolves before the member
  /// gives up.
  ///
  /// It bounds the response, not the socket: package:http has no per-request
  /// cancellation, so the underlying connection is abandoned rather than torn
  /// down. That leaks nothing a caller can observe.
  static const Duration defaultTimeout = Duration(seconds: 20);

  final http.Client _transport;
  final Uri _baseUrl;
  final Duration _timeout;

  /// Applied last, so a caller cannot remove them by accident.
  ///
  /// Passing a headers map is how `Authorization` gets attached, and a caller
  /// building one from scratch would otherwise drop content negotiation
  /// without noticing — producing an HTML error page the decoder cannot read,
  /// on the day something goes wrong.
  static const Map<String, String> _accept = <String, String>{
    'Accept': 'application/json',
  };

  Future<RmResponse> get(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
  }) => _send(
    () => _transport.get(_uri(path, query), headers: _headers(headers)),
  );

  Future<RmResponse> post(
    String path, {
    Map<String, Object?>? json,
    Map<String, String>? query,
    Map<String, String>? headers,
  }) => _send(
    () => _transport.post(
      _uri(path, query),
      headers: _headers(headers, hasJsonBody: json != null),
      body: json == null ? null : jsonEncode(json),
    ),
  );

  /// Sends a body to a target-state endpoint.
  ///
  /// Identical to [post] but for the verb, deliberately: the difference between
  /// the two is what the request MEANS, not how it is built, and giving `put`
  /// its own header or encoding rules would eventually make the two disagree
  /// about something neither of them decides.
  ///
  /// This exists because a PUT endpoint exists. The client carried only `get`
  /// and `post` while every command was a create or a transition, and adding a
  /// verb nothing called would have been the speculative surface this codebase
  /// keeps refusing.
  Future<RmResponse> put(
    String path, {
    Map<String, Object?>? json,
    Map<String, String>? query,
    Map<String, String>? headers,
  }) => _send(
    () => _transport.put(
      _uri(path, query),
      headers: _headers(headers, hasJsonBody: json != null),
      body: json == null ? null : jsonEncode(json),
    ),
  );

  void close() => _transport.close();

  /// Joins a request path onto the configured base, preserving both.
  ///
  /// Segment-wise rather than by string concatenation, which gets two things
  /// wrong that are easy to miss: `base + '/api'` doubles the separator when
  /// the base ends in one, and `Uri.resolve('/api/v1/me')` REPLACES the base
  /// path — so a backend deployed under `https://host/ridemate` would silently
  /// be called at `https://host/api/v1/me`. Empty segments are dropped, so a
  /// leading slash on the request path cannot escape the prefix.
  Uri _uri(String path, Map<String, String>? query) {
    final List<String> segments = <String>[
      ..._baseUrl.pathSegments.where((String s) => s.isNotEmpty),
      ...path.split('/').where((String s) => s.isNotEmpty),
    ];

    return _baseUrl.replace(
      pathSegments: segments,
      // Passing an empty map would append a bare '?', so absent stays absent.
      queryParameters: query == null || query.isEmpty ? null : query,
    );
  }

  Map<String, String> _headers(
    Map<String, String>? caller, {
    bool hasJsonBody = false,
  }) => <String, String>{
    ...?caller,
    ..._accept,
    if (hasJsonBody) 'Content-Type': 'application/json',
  };

  /// Runs a request and converts everything it can throw into [RmFailure].
  Future<RmResponse> _send(Future<http.Response> Function() request) async {
    final http.Response response;

    try {
      // The bound lives here, once, below every caller. Auth and session code
      // says nothing about timeouts, and a timed-out request is simply a
      // transport failure — the representation that already exists — rather
      // than a new error code the backend never sends.
      response = await request().timeout(_timeout);
    } on Object {
      // Every transport error, deliberately caught as one: ClientException,
      // SocketException, HandshakeException, and the TimeoutException the
      // bound above produces. Naming them individually would let an unnamed
      // one escape as itself, and the caller's response to all of them is
      // identical.
      throw const RmFailure.transport();
    }

    return _interpret(response);
  }

  RmResponse _interpret(http.Response response) {
    final int status = response.statusCode;
    final Map<String, Object?>? body = _decode(response);

    if (status >= 200 && status < 300) {
      // A success that carried a body which is not a JSON object is not
      // something the contract describes. Refusing beats handing the caller
      // something it has to guess about.
      if (response.bodyBytes.isNotEmpty && body == null) {
        throw RmFailure.fromBackend(
          status: status,
          code: RmErrorCode.unexpected,
          requestId: _requestIdHeader(response),
        );
      }

      return RmResponse(status: status, json: body);
    }

    // The documented envelope: {"error": {code, message, details?, request_id}}.
    // `message` is read past deliberately — see RmFailure.
    final Object? error = body?['error'];
    final Map<String, Object?>? fields = error is Map<String, Object?>
        ? error
        : null;

    final Map<String, Object?>? details =
        fields?['details'] is Map<String, Object?>
        ? fields!['details'] as Map<String, Object?>
        : null;

    return throw RmFailure.fromBackend(
      status: status,
      // Total by construction: a missing, malformed or unknown code all become
      // `unexpected` rather than throwing while handling a failure.
      code: RmErrorCode.fromWire(fields?['code']),
      requestId: _requestId(fields) ?? _requestIdHeader(response),
      // The reserved scalar keys, carried through verbatim and interpreted
      // nowhere here. Anything else in `details` is a field-keyed array of
      // validation messages and is not this layer's to surface. A non-string
      // value is dropped rather than coerced: a caller matching on it must be
      // matching on something the contract actually sent.
      reason: _scalar(details, 'reason'),
      currentStatus: _scalar(details, 'current_status'),
      nextChangeAt: _scalar(details, 'next_change_at'),
    );
  }

  /// One reserved scalar out of `details`, or null.
  ///
  /// A non-string value is dropped rather than coerced: a caller matching on
  /// one of these must be matching on something the contract actually sent.
  static String? _scalar(Map<String, Object?>? details, String key) {
    final Object? value = details?[key];

    return value is String ? value : null;
  }

  /// Decodes a JSON object body, or `null` if there is not one.
  ///
  /// UTF-8 explicitly, from the raw bytes. `http.Response.body` picks its
  /// encoding from the Content-Type charset and falls back to LATIN-1 when
  /// none is given — which is exactly what Laravel sends. Reading `.body`
  /// would quietly mangle every Turkish character the backend ever returns.
  Map<String, Object?>? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }

    try {
      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));

      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static String? _requestId(Map<String, Object?>? fields) {
    final Object? value = fields?['request_id'];

    return value is String ? value : null;
  }

  /// The correlation id also travels as a header, which is the only place it
  /// survives when the body is unreadable — precisely when it is most needed.
  static String? _requestIdHeader(http.Response response) =>
      response.headers['x-request-id'];
}
