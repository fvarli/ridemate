// ─────────────────────────────────────────────────────────────
// RideMate — A rename the server refused, said honestly
//
// ADR 0007 limits how often a display name may change, and the server alone
// enforces it. The edit screen only renders the refusal: in Turkish and in
// English, with the server's instant when it sent one, at a 360dp phone. It
// stays on the screen, keeps what the member typed, and leaves the profile
// state as the server last returned it.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridemate/core/api/rm_error_code.dart';
import 'package:ridemate/core/api/rm_failure.dart';
import 'package:ridemate/core/format/rm_formatters.dart';
import 'package:ridemate/core/profile/profile.dart';
import 'package:ridemate/core/widgets/rm_button.dart';
import 'package:ridemate/features/profile/application/my_profile_providers.dart';
import 'package:ridemate/features/profile/presentation/profile_edit_screen.dart';
import 'package:ridemate/l10n/app_localizations.dart';

import '../../support/fakes.dart';
import '../../support/pump.dart';

const Size kNarrowPhone = Size(360, 800);

const String _nextChangeAt = '2026-10-15T12:00:00Z';

RmFailure _tooSoon({String? nextChangeAt = _nextChangeAt}) =>
    RmFailure.fromBackend(
      status: 409,
      code: RmErrorCode.conflict,
      reason: 'display_name_change_too_soon',
      nextChangeAt: nextChangeAt,
    );

Future<(FakeProfileRepository, ProviderContainer)> _pumpEdit(
  WidgetTester tester, {
  required Locale locale,
  required Object saveError,
}) async {
  final FakeProfileRepository repository = FakeProfileRepository()
    ..saveError = saveError;

  await tester.pumpRmScreen(
    const ProfileEditScreen(),
    locale: locale,
    surfaceSize: kNarrowPhone,
    overrides: <Override>[
      profileRepositoryProvider.overrideWithValue(repository),
    ],
  );
  await tester.pumpAndSettle();

  final ProviderContainer container = ProviderScope.containerOf(
    tester.element(find.byType(ProfileEditScreen)),
  );

  return (repository, container);
}

Future<void> _rename(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  await tester.pump();
  await tester.tap(find.byType(RmButton));
  await tester.pumpAndSettle();
}

Future<AppLocalizations> _l10n(Locale locale) =>
    AppLocalizations.delegate.load(locale);

void main() {
  for (final Locale locale in const <Locale>[Locale('tr'), Locale('en')]) {
    group('In ${locale.languageCode}, at 360dp', () {
      testWidgets('a refused rename names the server\'s instant', (
        WidgetTester tester,
      ) async {
        final AppLocalizations l10n = await _l10n(locale);
        final (FakeProfileRepository repository, ProviderContainer container) =
            await _pumpEdit(tester, locale: locale, saveError: _tooSoon());

        await _rename(tester, 'İrem Kaya');

        final String when = RmFormatters(
          l10n.localeName,
          l10n: l10n,
        ).instant(DateTime.parse(_nextChangeAt));

        expect(
          find.text(l10n.profileEditNameChangeTooSoonUntil(when)),
          findsOneWidget,
        );
        // Not the generic conflict sentence, which would tell the member to
        // refresh and try again — advice that fails until the server's time.
        expect(find.text(l10n.errorConflict), findsNothing);

        // Still here, with what they typed, and the state is the server's.
        expect(find.byType(ProfileEditScreen), findsOneWidget);
        expect(find.text('İrem Kaya'), findsOneWidget);
        expect(repository.saved, <String>['İrem Kaya']);
        expect(
          container.read(myProfileProvider).value,
          isA<ProfileReady>().having(
            (ProfileReady s) => s.profile,
            'profile',
            const Profile(displayName: 'Ayşe Demir', initials: 'AD'),
          ),
        );

        expect(tester.takeException(), isNull);
      });

      testWidgets('without a readable instant, no time is invented', (
        WidgetTester tester,
      ) async {
        final AppLocalizations l10n = await _l10n(locale);
        await _pumpEdit(
          tester,
          locale: locale,
          saveError: _tooSoon(nextChangeAt: 'not-a-time'),
        );

        await _rename(tester, 'İrem Kaya');

        expect(find.text(l10n.profileEditNameChangeTooSoon), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a conflict with no reason keeps the shared copy', (
        WidgetTester tester,
      ) async {
        final AppLocalizations l10n = await _l10n(locale);
        await _pumpEdit(
          tester,
          locale: locale,
          saveError: const RmFailure.fromBackend(
            status: 409,
            code: RmErrorCode.conflict,
          ),
        );

        await _rename(tester, 'İrem Kaya');

        expect(find.text(l10n.errorConflict), findsOneWidget);
      });
    });
  }
}
