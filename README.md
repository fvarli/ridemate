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

Messages is the one remaining placeholder, because the design has no conversation list.

**Still mock presentation data** — the Trust Score with its tier and factors, Home, Route
Details, Active Trip and Safety. There is no identity-verification provider, no payments, no
location and no maps vendor.

**Production sign-in is not operational until an SMS adapter is configured.**

Nothing is computed from that data either: there is no matching, ranking, pricing or
Trust Score logic anywhere in the client, and a real discovered journey is rendered in the
order the server sent it. Phase 12 **removed** Search's seat, date, sort and trust filters
rather than collecting values the endpoint does not accept — a control whose preference never
reaches the server teaches a member to trust a filter that does not exist. `Evcil hayvan yok`
remains presentation only, pending legal, safety and product review. The Create route cost
share is read-only for the same reason. `İstek gönder` on the fixture-backed Route Details
shows an honest message and creates no sent state; a discovered result offers no such control
at all. See [`docs/architecture.md`](docs/architecture.md).

Chat sends nothing. There is no messaging backend, no delivery or read state and no
typing indicator, so the send button says plainly that the message was not sent and adds
nothing to the conversation. Its safety banner also differs from the comp on purpose: the
approved wording tells you to pay inside the app, and there is no payment feature, so it
keeps the safety advice without the false claim.

Profile shows a Trust Score and a four-factor breakdown of it. **None of it is calculated.**
There is no scoring service, so every figure is copied from the design — including the ones
that nearly reconcile: the four factors mean 91.5 against a displayed 92. A test pins that as
a coincidence, because turning it into a formula would be authoring the scoring policy rather
than fixing a rounding error.

The design's reputation summary — a 4.9 average over 73 reviews, a histogram and four tag
counts — followed the same rule until Phase 15, which **removed it** rather than sourcing it.
Reviews are real now and deliberately publish no aggregate: no average, no total, no
distribution, not even to the member the reviews are about. A test asserts nothing in the
shipped tree names one.

**Active Trip and the Safety Center are debug-only.** Reaching a trip in progress
honestly needs a request, an acceptance and a departure, none of which exist — and rather
than fake that lifecycle to unlock a screen, the route is left out of release builds
entirely. It carries an SOS control with no emergency behaviour and a footer saying your
live location is shared with two emergency contacts, which is not true of anything.

The Safety Center is withheld for the same reason and more sharply. Its SOS card promises
that pressing it sends your location and journey to your emergency contacts and to our
team; a tile offers to call 112; a row says two trusted contacts have been added. There
is no backend, no telephony, no location and no contact store, so none of that is true.
Softening the approved safety copy would leave a surface that still reads as real, so the
copy ships as approved and the route stays out of release builds instead. The design
draws **one** of the eleven states an SOS control would need, and the two most likely
real outcomes — permission denied, no contacts added — are among the ten it does not.
[`docs/architecture.md`](docs/architecture.md) records the state model and the five
things that must exist before the screen can be reached at all.

Every screen delivers the **approved design surface**, not a production-complete
feature. Create route still has no departure date or time control, so a one-off journey
cannot say when it leaves; the Safety Center's three tool rows point at a trusted-contacts
editor, a QR scanner and a block/report form that were never drawn. All of it is listed in
[`docs/design-system.md`](docs/design-system.md) §8. With the designed screens now built,
that list is the input to the dedicated product-gaps phase.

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
