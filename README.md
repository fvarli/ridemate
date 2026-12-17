# RideMate

Trust-first community ride sharing for İstanbul.

RideMate is **not** taxi or ride-hailing. People already travelling in similar
directions discover and match with each other, share the journey, and may share
legitimate journey costs. Identity verification, reputation, safety preferences and
emergency surfaces are first-class product concepts, not add-ons.

## Status

**Phase 15 — members can rate each other once a Trip is marked completed.**
The design system (Phase 1) is done, and Onboarding, Home, Search, Match Results, Route
Details, Create route, Chat and Profile are implemented, plus the screens the design implies
and never draws: phone entry and passcode entry, and the ones it does not draw at all — My
Routes, My Requests, Trip Status, and the reviews a member has received.

**Signing in is real.** Phone number → one-time passcode → a session that survives a restart,
rotates its credential, detects a stolen refresh token, and can be revoked. Registration and
sign-in are one flow, because a verified number either belongs to an account or does not and
the server decides which — so asking cannot reveal who is already a member.

**Publishing, listing and cancelling a journey are real** (Phase 10), **the member's own name
and initials are real** (Phase 11), and **discovery is real** (Phase 12): Search sends two
catalogue endpoints and Match Results renders the journeys the server returns, newest first.

**Asking for a seat is real** (Phase 13), **whether a journey was made is real** (Phase 14 —
the driver says a trip started, completed or was abandoned, and nothing infers it from a
clock), and **reviews are real** (Phase 15): once the driver has marked the Trip completed,
each side may rate the other once, from one to five, within fourteen days. A rating is
released to the person it is about only when they have rated back or the window has closed.
As in Phase 14, `completed` is a state the driver put the Trip in — not evidence that anybody
boarded, was collected or travelled.

Active Trip, the Safety Center and now **Verification** are built and tested but reachable
**only in debug builds**. Verification joined them because its email step reads `Doğrulandı`
from a fixture, its progression is scripted and its Trust Score has no engine — statements
that were harmless while every account was imaginary and are false claims about a real
member's account now. The screen, its fixtures, its tests and its goldens all remain; only
the release entry point is gone. `docs/architecture.md` records the five conditions for its
return.

The release Home and Profile use member data from the API. Route creation accepts
a departure date/time or a weekday schedule. Discovery matches catalogue endpoints
and lets a passenger request a date. The driver can decide the request and move an
accepted trip through its lifecycle. Reviews use completed trips and follow the
server's blind-review policy.

The internal pilot uses operator-relayed phone passcodes. There is no SMS delivery
to testers. The operator relays a code only to an invited tester who has acknowledged
the pilot privacy notice.

Messages is a localized placeholder. Chat, fixture-backed Route Details, Active
Trip, Verification and the Safety Center are development previews. Live location,
scoring, identity verification, payments and messaging are outside the internal
pilot's scope. See [Architecture](docs/architecture.md).

## Requirements

| Tool | Version |
|---|---|
| Flutter | 3.41.1 (stable) |
| Dart | 3.11.0 |
| Android SDK | 36.x, JDK 21 |
| Xcode | required for iOS builds (not available on the current dev machine) |

Platforms: **Android + iOS only**. `linux/`, `macos/`, `windows/` and `web/` are
intentionally not generated.

## Setup

```bash
flutter pub get
```

## Quality gates

All gates run from one reproducible entry point:

```bash
./tool/check.sh
```

which runs, and requires a clean result from:

```bash
dart format --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

Analyzer infos are fatal on purpose — a lint that is only a suggestion is a lint that
accumulates.

CI runs that same script rather than a copy of its steps, so the two cannot drift.
Goldens stay out of CI deliberately — they are host-dependent, and the workflow header
records both the reason and what would change it.

**Expected toolchain: Flutter 3.41.1 (stable).** `pubspec.yaml` declares a floor, since a
pubspec cannot pin the SDK itself; the exact version is pinned in
`.github/workflows/check.yml`. No version manager is used.

## Release builds

Release signing **fails closed**. There is no debug-key fallback:

```bash
flutter build apk --release          # fails unless android/key.properties exists
```

`android/key.properties` is git-ignored and must never be committed. See
[`docs/release/RELEASE_IDENTITY.md`](docs/release/RELEASE_IDENTITY.md) for how the upload
key is created. For structural checks only, an explicitly unsigned artifact:

```bash
flutter build apk --release -Pridemate.allowUnsignedRelease=true
```

## Running

The backend URL is supplied at build time and has no default. A build without
it refuses to start, with a message naming the variable — rather than silently
choosing an endpoint.

```bash
# Android emulator — 10.0.2.2 is the host machine as the emulator sees it
flutter run --dart-define=RIDEMATE_API_BASE_URL=http://10.0.2.2:8000

# Physical Android device — forward the port, then use loopback
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=RIDEMATE_API_BASE_URL=http://127.0.0.1:8000
```

`adb reverse` is preferred over the machine's LAN address: it needs no
`--host=0.0.0.0` on `php artisan serve`, works on any network, and survives a
DHCP lease change.

Only `http` and `https` are accepted. Cleartext is permitted for `10.0.2.2`,
`127.0.0.1` and `localhost` **in debug builds only**, through
`android/app/src/debug/res/xml/network_security_config.xml`. Release builds keep
Android's default and deny cleartext everywhere.

### Private staging on a physical Android device

Start the SSH staging tunnel from the backend runbook. With the tunnel listening on
workstation loopback and an authorized USB device attached:

```bash
adb devices -l
adb reverse tcp:18083 tcp:18083
flutter run --debug --dart-define=RIDEMATE_API_BASE_URL=http://127.0.0.1:18083
# Or build the debug-signed sideload artifact and install it:
flutter build apk --debug --dart-define=RIDEMATE_API_BASE_URL=http://127.0.0.1:18083
adb install build/app/outputs/flutter-apk/app-debug.apk
```

Use synthetic accounts and have the staging operator relay their codes. Sign in,
restart and confirm session recovery, then sign out and confirm the app returns to
sign-in. Use a driver, passenger and unrelated account for publish → discover →
request → accept → complete, and check that the unrelated account cannot obtain
private request data. Pause the tunnel to verify the network failure and retry
state. Remove the port forward when finished with `adb reverse --remove tcp:18083`.

The pilot APK uses the explicit HTTPS endpoint and the Velora release key. The
debug sideload uses the same application ID and a different signing certificate.
If Android refuses an in-place install of the pilot APK, uninstall the staging
build first. This clears its device-local data.

The design-system gallery is available in debug builds at `/gallery`.

An Android emulator or physical device must be started first (`flutter devices`).
iOS requires macOS with Xcode.

## Documentation

| Document | Contents |
|---|---|
| [`docs/architecture.md`](docs/architecture.md) | Structure, technical decisions and their rationale, backend boundary, safety constraints |
| [`docs/design-system.md`](docs/design-system.md) | Token derivation from the design source, the 1.4239 scale rule, color/type/spacing inventory, Turkish formatting rules |
| [`docs/release/RELEASE_IDENTITY.md`](docs/release/RELEASE_IDENTITY.md) | Permanent application identifiers and store identity |
| [`docs/ai/SESSION_HANDOFF.md`](docs/ai/SESSION_HANDOFF.md) | Current phase, state of both repos, decisions, next task — read first in a new session |
| `docs/claude-designs/` | **Immutable** design reference — never edit or reformat |

## Design reference

`docs/claude-designs/RideMate App.dc.html` is the authoritative visual reference:
15 screens (12 unique + 3 dark-mode variants). It is treated as read-only.
All twelve are now implemented.

All values visible in it — amounts, Trust Scores, names, routes — are **mock data**.
No backend or business rule is inferred from them, and the file is not authoritative for
facts the backend does not know: where a comp draws a figure no service can supply, the
figure is removed rather than simulated. `docs/design-system.md` records each such case.
