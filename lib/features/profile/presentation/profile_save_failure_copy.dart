// ─────────────────────────────────────────────────────────────
// RideMate — Why the server would not save a display name
//
// THE SERVER DECIDES, THIS ONLY SAYS SO
//
// ADR 0007 limits how often a name may change, and the rule is the server's
// alone. Nothing here knows the windows, reads a clock or compares instants:
// it branches on `details.reason` and, when the server said when a change
// becomes allowed, renders that instant in the reader's zone. No countdown.
//
// An unreadable `next_change_at` falls back to the sentence without a time
// rather than inventing one. Any other failure keeps the shared copy.
// ─────────────────────────────────────────────────────────────

import '../../../core/api/rm_error_copy.dart';
import '../../../core/api/rm_failure.dart';
import '../../../core/format/rm_formatters.dart';
import '../../../l10n/app_localizations.dart';

/// The wire reason for a display-name change refused as too soon.
const String displayNameChangeTooSoon = 'display_name_change_too_soon';

/// What to put in front of the member when a profile save is refused.
String profileSaveFailureCopy(AppLocalizations l10n, RmFailure failure) {
  if (failure.reason != displayNameChangeTooSoon) {
    return failure.copy(l10n);
  }

  final String? wire = failure.nextChangeAt;
  final DateTime? next = wire == null ? null : DateTime.tryParse(wire);

  if (next == null) {
    return l10n.profileEditNameChangeTooSoon;
  }

  return l10n.profileEditNameChangeTooSoonUntil(
    RmFormatters(l10n.localeName, l10n: l10n).instant(next),
  );
}
