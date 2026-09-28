// ─────────────────────────────────────────────────────────────
// RideMate — API failures
//
// Everything that can go wrong between calling the backend and holding a
// decoded response, expressed as one type.
// ─────────────────────────────────────────────────────────────

import 'rm_error_code.dart';

/// A request that did not produce a usable response.
///
/// WHAT IS NOT HERE, AND WHY
///
/// The backend's `message`. It is developer-facing English, the contract says
/// clients must never display it, and the surest way to honour that is to make
/// it unavailable rather than to rely on nobody reaching for it. Presentation
/// maps [code] to its own localized copy; there is no second source of truth
/// to fork.
///
/// Also absent: any `package:http` type. A caller outside core/api never sees
/// a ClientException, a SocketException or a FormatException, so swapping the
/// transport is a change inside this directory.
final class RmFailure implements Exception {
  /// The backend answered, and said no.
  const RmFailure.fromBackend({
    required int this.status,
    required this.code,
    this.requestId,
    this.reason,
    this.currentStatus,
    this.nextChangeAt,
  });

  /// The backend never answered: no connection, a dropped socket, a timeout.
  ///
  /// Deliberately one case. Distinguishing "DNS failed" from "connection
  /// refused" would be more information than any caller can act on — the
  /// answer to all of them is the same, and it is not a retry loop.
  const RmFailure.transport()
    : status = null,
      code = RmErrorCode.unexpected,
      requestId = null,
      reason = null,
      currentStatus = null,
      nextChangeAt = null;

  /// The HTTP status, or `null` when nothing was received.
  final int? status;

  /// The contract code, or [RmErrorCode.unexpected] for anything undocumented.
  final RmErrorCode code;

  /// The backend's correlation id, when it supplied one.
  ///
  /// The only diagnostic that survives. It is not a credential and carries
  /// nothing about the member, so it is safe to show in a copyable "report
  /// this" affordance — which is what makes a screenshot enough to find the
  /// matching server log line.
  final String? requestId;

  /// The stable machine string at `error.details.reason`, when one was sent.
  ///
  /// The API contract reserves three scalar keys inside `details` —
  /// `reason`, `current_status` and `next_change_at` — alongside the
  /// field-keyed arrays that validation errors use. All are preserved
  /// verbatim here and interpreted nowhere in `core/`: which values exist, and
  /// what any of them means, belongs to the feature that asked. This layer
  /// only refuses to lose them.
  ///
  /// A domain that needs one reads it from here. **Nothing may infer it from
  /// `message`, which is developer-facing English no client displays, or from
  /// the status alone, which several distinct outcomes share.**
  final String? reason;

  /// The state a resource is actually in, at `error.details.current_status`.
  ///
  /// Sent only where the backend judged the caller entitled to see it, so its
  /// absence is meaningful and is never filled in from somewhere else.
  final String? currentStatus;

  /// When a refused change becomes allowed, at `error.details.next_change_at`.
  ///
  /// Verbatim, unparsed: the feature that asked decides what it means. Only
  /// the display-name refusal sends it today (ADR 0007), and the client shows
  /// it — it never counts down to it or decides anything from it.
  final String? nextChangeAt;

  /// Whether the request never reached the backend.
  ///
  /// Derived rather than stored: a status arrives if and only if there was a
  /// response, so a separate flag would be a second way to say the same thing
  /// and a chance for the two to disagree.
  bool get isTransport => status == null;

  @override
  String toString() => isTransport
      ? 'RmFailure(transport)'
      : 'RmFailure($status, ${code.name}${requestId == null ? '' : ', $requestId'})';
}
