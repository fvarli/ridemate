# RideMate — Session Handoff

> Durable handoff for the next engineering session (human or AI). Update this file at the end of
> every meaningful session; do not create a second handoff document. Covers **both** repositories:
>
> * Flutter: `/home/fvarli/Desktop/MobileProjects/ridemate` (this repo)
> * Backend: `/home/fvarli/Desktop/LaravelProjects/ridemate-backend`
>
> **Last updated:** 2026-12-16 (Europe/Istanbul) — session: Velora release identity (Phase 4).

## 1. Project goal

A safe, auditable **internal pilot / MVP** (invite-only, about 5–20 testers, İstanbul) as soon as
reasonably possible: SAFE MVP → REAL DEVICE → REAL INTERNAL USERS → FEEDBACK → ITERATE. Do not
turn it into an endless infrastructure exercise, but never trade away auth security, tenant
isolation, data protection, signing integrity, deployment integrity, backups, the KVKK/privacy
prerequisite or release-identity correctness.

## 2. Current phase

| # | Phase | State |
|---|---|---|
| 1 | Development hardening | DONE |
| 2 | Identity/security hardening | DONE |
| 3 | Git history cleanup (AI trailers removed) | DONE — never repeat, never force-push again |
| 4 | Velora release identity | **DONE (this session)** |
| 5 | Pilot server infrastructure | **NEXT** |
| 6 | Backend CI/CD | next |
| 7 | Android signing (upload key) | next — owner action |
| 8 | Signed APK | next |
| 9 | Real-device E2E | next |
| 10 | Internal pilot gate | next |
| 11 | MVP pilot usage | goal |

## 3. Completed checkpoints

* History rewrite verified (commit count, trees, authors, dates, parents preserved; trailers
  removed). Old GitHub mains: Flutter `56b20f3`, backend `b3c3624`. Do not trust those SHAs.
* Velora identity migration: `com.lunexa.ridemate` → `com.velora.ridemate` on Android
  (applicationId, namespace, Kotlin package path) and iOS (Runner + RunnerTests bundle ids).

## 4. Git SHAs (end of this session)

| Repo | main | Notes |
|---|---|---|
| Flutter | identity commit `874339f`; this handoff is the commit after it | see `git log --oneline -3` |
| Backend | `92ee5e6` | unchanged this session |

No open PRs and no branches other than `main` in either repo (checked 2026-12-16).

## 5. Server facts

* Pilot host `68.183.70.30`, Ubuntu 24.04.4, nginx 1.24, PHP 8.3 default + **8.4 for RideMate**,
  PostgreSQL 16 (PostGIS package may be missing — no sibling uses it). No Docker. No Redis.
  `QUEUE_CONNECTION=sync`.
* Hostname `api.ridemate.ferzendervarli.com`. DNS in Cloudflare, managed **only by the owner**.
  Intended **DNS-only**; as of the backend runbook the record did not exist yet.
* `RIDEMATE_TRUSTED_PROXIES` stays **unset** (DNS-only; nginx already handles Cloudflare real IP
  globally). No extra proxy layer.
* Shared host also runs Purrenade and Vertex (reference implementations only — never modify, never
  read their secrets). Use the address, not the `server` SSH alias.
* Isolation model: dedicated app user, DB + role, PHP-FPM pool + socket, nginx vhost, backup helper,
  restricted deploy permissions. The generic `deploy` user can reach other apps — do not reuse its
  privilege model for RideMate deploys. Root work = a reviewed, idempotent bootstrap script the
  owner runs; no permanent root SSH.

## 6. Deployment status

**Not deployed.** Runbook: backend `docs/pilot-deployment.md` (status: prepared, not deployed).
Deploy directory decision: `/var/www/ridemate-backend`.

## 7. Release identity (authoritative: `docs/release/RELEASE_IDENTITY.md`)

| Item | Value |
|---|---|
| Brand / owner / Play publisher | **Velora** (joint project; separate Velora Play account; Apple later) |
| Android applicationId + namespace | `com.velora.ridemate` — permanent after first Play upload |
| iOS bundle id | `com.velora.ridemate` (`.RunnerTests` for tests) |
| Display name | RideMate (`android:label`, `CFBundleDisplayName`); `CFBundleName` `ridemate` |
| Support email | `hello@uselunexa.com` — kept on purpose |
| Privacy URL | `https://uselunexa.com/privacy/ridemate` (+ `/tr/`) — kept on purpose |
| Website | `https://uselunexa.com` — kept for now |
| Upload key (future) | `/home/fvarli/upload-keystores/ridemate_upload.jks`, alias `ridemate_upload`, PKCS12 — **not created** |
| Firebase / deep links / OAuth | none exist |

## 8. Important decisions (do not re-litigate)

* RideMate is **Velora**, not Lunexa. Never use Lunexa Play accounts or Lunexa app keys.
* Suspension semantics: FINAL. `rule_no_pets`: KEEP for pilot.
* Operator-relayed pilot OTP: implemented; relay acknowledgement required outside local/testing.
* KVKK/privacy notice is a participation prerequisite; no new consent flow.
* Pilot rate limits (env): `RIDEMATE_LIMIT_REFRESH=100`, `RIDEMATE_LIMIT_OTP_REQUEST=50`,
  `RIDEMATE_LIMIT_OTP_VERIFY=50`; per-number limits and registration limits unchanged.
  Already documented in backend `docs/pilot-deployment.md` §3 — set them in the server `.env`.
* Deploy pipeline shape: Purrenade-style exact-SHA `workflow_dispatch`, `production` Environment,
  backup → migrate → activate → health (runbook "Planned automation"). Purrenade is a reference,
  not a template.
* GitHub Actions quota: do not investigate before 2027-01-01 unless a run actually fails on quota;
  fallback is the same deploy script run locally on a validated SHA.

## 9. Constraints

* No AI attribution in commits/PRs (no `Co-Authored-By`, `Claude-Session`, "Generated with").
  Use the existing global Git identity; never change Git config.
* Stop before: identity change after first Play upload, signing-key creation, production data
  deletion, destructive restore, force push, Cloudflare/DNS changes, touching unrelated projects.
* RAM: Gradle via `/home/fvarli/Desktop/MobileProjects/lunexa-tools/ops/heavy.sh gradle -- <cmd>`,
  ≥ 3 GB free first.
* Token discipline: targeted reads, summarize logs.

## 10. Known blockers (all owner-side)

* DNS `A` record `api.ridemate` → `68.183.70.30`, DNS-only (Cloudflare).
* Velora Google Play Developer account (needed before Phase 8 upload, not before a sideloaded APK).
* Upload key creation (interactive keytool, owner types the password).
* Published KVKK/privacy notice reachable at the privacy URL before testers join.

## 11. Known risks

* The privacy URL and support email live on the Lunexa domain while the Play publisher is Velora.
  Play accepts this, but it mixes the ecosystems on a public surface; moving them is a separate
  product/legal decision (the URL in the Play listing must keep serving the notice).
* PostGIS may not be installed on the host; bootstrap must check before migrations.
* First deploy is manual; CI/CD (Phase 6) not yet built.

## 12. This session (2026-12-16)

Done:
* Read-only preflight of both repos; identity audit (table in session report).
* Migrated Android applicationId/namespace, moved `MainActivity.kt` to
  `android/app/src/main/kotlin/com/velora/ridemate/`, iOS bundle ids (6 lines).
* Strengthened `test/app/release_copy_test.dart`: namespace, Kotlin package path, no
  `com/lunexa` source dir, no `com.lunexa` in Gradle/Manifest/pbxproj/Info.plist.
* Rewrote `docs/release/RELEASE_IDENTITY.md` for Velora (owner, publisher, rationale, kept-on-purpose
  surfaces, ecosystem separation, verification line).
* Created this handoff.

Not done (out of scope): signing key, Play upload, server bootstrap, deployment, backend changes
(the backend carries no app-identity reference; its only `uselunexa` match is a mail test fixture,
and `MAIL_FROM_ADDRESS` is a deployment value).

## 13. Tests run

* `dart format --set-exit-if-changed .` PASS
* `./tool/check.sh` PASS — analyze clean, 1519 tests passed (goldens excluded by design)
* `flutter build apk --debug` PASS; `aapt2 dump badging`: package `com.velora.ridemate`,
  launchable activity `com.velora.ridemate.MainActivity`.
* Backend: not run (no backend change).
* GitHub CI on the pushed head: see session report.

## 14. Files changed

`android/app/build.gradle.kts`, `android/app/src/main/kotlin/{lunexa→velora}/ridemate/MainActivity.kt`,
`ios/Runner.xcodeproj/project.pbxproj`, `test/app/release_copy_test.dart`,
`docs/release/RELEASE_IDENTITY.md`, `docs/ai/SESSION_HANDOFF.md`.

## 15. Exact next task — Phase 5: pilot server infrastructure

1. Read-only host inventory over SSH (as `deploy`, no secrets): nginx vhosts list, PHP 8.4 FPM pools,
   PostgreSQL version and whether `postgresql-16-postgis-3` is installed, disk, existing backup
   helpers, sudoers shape. Record facts, not secrets.
2. Write `ridemate-backend/ops/bootstrap-root.sh` (or the existing convention): idempotent,
   reviewed, run by the owner as root — creates the `ridemate` OS user, dedicated deploy account
   with exact-command sudoers, PHP 8.4 FPM pool + socket, PostgreSQL role + DB + PostGIS,
   `/var/www/ridemate-backend` with correct ownership, nginx vhost (HTTP first, then certbot),
   root-owned argument-free pre-migration backup helper.
3. Owner creates DNS record and runs the script; then first manual deploy per runbook §6–§9 with
   the pilot rate-limit env values; health/ready checks.

## 16. Manual owner actions

* Cloudflare: `A` record `api.ridemate` → `68.183.70.30`, Proxy status **DNS only**.
* Later: run the bootstrap script as root; create the upload key; open the Velora Play account;
  decide whether support email/privacy URL ever move to a Velora domain.

## 17. Useful commands

```bash
git -C /home/fvarli/Desktop/MobileProjects/ridemate log --oneline -3
git -C /home/fvarli/Desktop/LaravelProjects/ridemate-backend log --oneline -3
gh run list -R "$(git -C /home/fvarli/Desktop/MobileProjects/ridemate remote get-url origin | sed 's#.*github.com[:/]##;s#\.git$##')" -L 3
rg -n 'com\.(lunexa|velora)\.ridemate' android ios test     # identity surfaces
./tool/check.sh                                              # Flutter gates
flutter test test/app/release_copy_test.dart                 # identity tests
```

## 18. Reference docs

* `docs/release/RELEASE_IDENTITY.md` — identity, signing, signed-APK verification
* Backend `docs/pilot-deployment.md` — host, TLS/proxies, rate limits, env, DB, deploy, relay, backups
* Backend `docs/decisions/` — ADRs 0001–0008
* `README.md` — project overview and build commands

## 19. Stale assumptions — do NOT trust

* Any `com.lunexa.ridemate` reference in older notes, chats or memory — superseded 2026-12-16.
* "Owner: Lunexa" / "second app on the unified com.lunexa root" — superseded.
* Pre-rewrite SHAs (`56b20f3`, `b3c36248…`).
* Backend runbook's "`api.ridemate` has no DNS record" — re-check; the owner may have created it.
* Host layout in runbook §1.1 is "to confirm", not observed.
