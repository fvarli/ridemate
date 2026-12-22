# RideMate — Session Handoff

> Single durable handoff for both repositories. Update this file at every meaningful checkpoint.
> Do not create a parallel handoff.
>
> Flutter: `/home/fvarli/Desktop/MobileProjects/ridemate`
> Backend: `/home/fvarli/Desktop/LaravelProjects/ridemate-backend`
> Last updated: 2026-12-22 (Europe/Istanbul), first physical-device run and staging smoke tool.

## 1. Goal and phase

Invite 5–20 İstanbul testers to a safe internal pilot. The path is synthetic staging →
release-signed build on a real Android device → dedicated HTTPS pilot API → privacy
acknowledgement and invitations → feedback. Complete independent tasks in parallel.

| Phase | State |
|---|---|
| Development and identity/security hardening | Complete |
| Git history cleanup and Velora identity | Complete. Never repeat cleanup or force-push |
| Phase 5, staging and pilot infrastructure | Staging deployment rehearsed locally. Shared host awaits owner bootstrap, dedicated VPS pending |
| Phase 6, deployment and CD | Exact-SHA manual staging sequence reviewed. Production manual deploy before enabling CD |
| Phases 7–9, Android signing, APK, real device | Debug APK passed the member journey on a physical phone against a local staging-profile API. Production upload key pending |
| Phases 10–11, privacy gate and pilot | Pending |

## 2. MVP scope and evidence

| Capability | Backend / Flutter | Local staging rehearsal | Remaining |
|---|---|---|---|
| Phone OTP, profile, session | Operator relay on API, sign-in/setup/session refresh/logout in app | Relay, create, rotate and revoke pass; resend cooldown confirmed | Restart, update, revoked session pass on device. Repeat over SSH on shared staging |
| Member data boundaries and suspension | Ownership checks, session revocation and suspended driver hidden from discovery | Unrelated member denied request reads and writes. Suspension revokes, restore returns route to discovery | None. Device shows "Your session has ended" |
| Journey lifecycle | Publish once/weekday, list, discover by exact endpoints, request/decide a date, start/complete/abort, private review | Publish → discover → request → accept → start → complete → review passed | None on the device: both roles passed 2026-12-22 |
| Errors, limits and health | OpenAPI contract, typed client errors, request IDs, rate limits, PostgreSQL/PostGIS readiness | 401/404/422/429, liveness and readiness passed. Full suite covers per-IP thresholds | Dedicated-host client-IP check. Offline command and retry passed on device |
| Deployment and recovery | Staging and production profiles, least-privilege peer roles and scoped backups | UTF-8 migrations, catalogue, staged config/route cache, dump and disposable restore passed | Root bootstrap, repeat checks on staging, dedicated HTTPS deploy |

A (release blockers): dedicated HTTPS endpoint, production signing, and privacy
notice/acknowledgement/invite gate. No missing core application feature identified
in the repo review. B (pilot important): repeat the smoke on the shared host, verify
production TLS and recovery, and make an operator available for relays. C (post-pilot):
real SMS, messaging, maps/live location, payments, verification, scoring, and an operator
tool for suspended accounts' pending/active objects. D (stale): fixture-based Home and
Profile descriptions and claims that route creation has no date/time picker. Release
Home/Profile use the API, and route creation has departure controls. Messages is an
honest placeholder; fixture-backed Route Details, Chat, Safety Center, Verification and
Active Trip stay development-only. No extra KVKK consent UI is in scope.

## 3. Canonical Git state and changes

* Never write "the current SHA" of this file here: a commit cannot contain its own SHA. Use
  `git rev-parse HEAD`. The SHAs below are the last commits that changed code.
* Flutter code: `5e14963e746183aa20edee7158deb8375c312bcf`, CI run 51004458631 green (the
  APK job needed one rerun: Maven answered 429 to the runner).
* Backend: `d00df5bb9920e21af1c09c100558064cd5579d81`, CI run 51004464029 green. It adds only
  `tool/staging-smoke.py` and its runbook paragraph. Application code is unchanged since
  `21f747143a2138f8020cb5fe022aa8320ddcf65c`.
* Fixed 2026-12-22, during the device run: ask/withdraw/accept/decline succeeded on the
  server but were reported as failures, because the client required `my_review` in command
  answers (only the two listings carry it); Home stayed stale after publish, cancel, trip
  commands and asking; a published draft stayed filled in and a second tap duplicated the
  route; the departure date was cut off at phone width.
* Started on clean mains, synchronized to origin, with only main and no open PRs in either
  repository. Use the commands below to verify CI per SHA.
* CI gates both repositories. Production CD has no workflow or configured deployment in
  this session. Runbook captures dispatch, trusted revision, production Environment,
  backup, migrate, activate, health and readiness. Enable CD after first verified manual
  pilot deploy. December 2026 quota rule unchanged.

## 4. Shared host, staging only

* Host `68.183.70.30`, Ubuntu 24.04.5 LTS, nginx 1.24, PHP 8.4 FPM, PostgreSQL 16.16
  on loopback. Prior inventory in `9cf171f` records listening services and extensions.
  Targeted read-only recheck found about 594 MiB available RAM, 1009/1023 MiB swap in use
  and 3.4 GiB free on /var/www's filesystem. No staging account, directory, nginx site or
  PostGIS installed. The generic deploy user's sudo grants do not cover staging bootstrap.
* Shared nginx and sibling PHP workers use `www-data`. Never put production data, keys or
  invited pilot traffic on this host. No identity, nginx, FPM, firewall or sibling changes.
* Runbook §1.2 uses `ops/bootstrap-root.sh staging` to provision OS user and PostgreSQL
  role/database `ridemate_stage`, checkout owner `ridemate_stage-deploy`, checkout
  `/var/www/ridemate-staging`, and backup helper `/usr/local/sbin/ridemate_stage-backup`
  into `/var/backups/ridemate_stage`. PostgreSQL uses Unix-socket peer, UTF-8 and PostGIS.
  No root work has taken place on the shared host.
* After deploy, run the synthetic-only Laravel process on `127.0.0.1:18083` as the staging
  OS user in the foreground. Developer traffic goes through SSH. Other processes on the
  shared host can reach loopback. Do not bind it to a public interface. Stop it after testing.
* Staging uses `APP_ENV=staging`, debug false, private fresh key, DB cache, sync queue,
  operator relay plus explicit acknowledgement, limits 50 OTP request / 50 verify /
  100 refresh, and unset trusted proxies. Staging DB, relay files and backups are synthetic.

## 5. Dedicated production pilot

* Owner must provide a dedicated Ubuntu 24.04 VPS with public IPv4, 2 GB RAM minimum,
  preferably 2 vCPU and at least 25 GB disk, SSH and inbound 80/443. No instance provisioned.
* `api.ridemate.ferzendervarli.com` still resolved publicly to `68.183.70.30` on
  2026-12-17, with HTTP 421 and TLS SNI rejected. Keep Cloudflare owner-managed. When
  the dedicated host passes the vhost HTTP check, owner changes the existing DNS-only
  `api.ridemate` A record to its IPv4. Then verify DNS, issue TLS and verify HTTPS/redirect.
* Dedicated nginx → PHP 8.4 FPM → Laravel → PostgreSQL 16/PostGIS. Run the production
  foundation script with no profile argument. Complete the dedicated FPM/nginx setup and
  scoped deployment access there. Use manual exact-SHA deploy, verified DB backup and
  restore, and `/health`, `/ready`, migration status and operator OTP checks.
* For direct DNS-only HTTPS keep `RIDEMATE_TRUSTED_PROXIES` unset. Keep DB cache and sync
  queue. Pilot rate limits are 50/50/100, with per-number and registration policies untouched.

## 6. Release, device and privacy

* Velora Android/iOS identifier `com.velora.ridemate`. Earlier `com.lunexa.ridemate`
  is obsolete. Support `hello@uselunexa.com` and privacy links
  `https://uselunexa.com/privacy/ridemate` and Turkish variant remain intentional.
* Explicit build define `RIDEMATE_API_BASE_URL` has no fallback. Debug staging uses
  `http://127.0.0.1:18083` with SSH tunnel and `adb reverse` on the workstation.
  The pilot release uses `https://api.ridemate.ferzendervarli.com`.
* Staging APK `build/app/outputs/flutter-apk/app-debug.apk`, built from `5e14963`, SHA-256
  `3c3887ca2a2cd452d01ce5ecd5f2adead175da39e2b36c79653903e92f35e5c5`. Installed on an
  OPPO CPH2021 (Android 11). A pilot APK has a different certificate, so uninstall the
  debug app first; that clears its local data.
* Known pilot limitation, by design: a cold start without network shows the sign-in screen
  but keeps the credential. Tell testers to reconnect and reopen the app, not to ask for a
  new code. A cancelled route still shows Start, and the server refuses it.
* Production upload key remains uncreated by this session. At the authorized signing
  checkpoint, owner types password interactively for
  `/home/fvarli/upload-keystores/ridemate_upload.jks`, alias `ridemate_upload`, PKCS12.
  Follow `docs/release/RELEASE_IDENTITY.md`. No Play upload. A signed pilot sideload is
  sufficient for first testers. Velora Play account remains an owner distribution task.
* **The recorded privacy URLs return 404** (`/privacy/ridemate` and `/tr/privacy/ridemate`,
  checked 2026-12-22). No notice text exists in either repository.
* Before any invite, owner publishes approved privacy/KVKK notice and records the invited
  tester's acknowledgement. Operator relays a passcode only to an invited, acknowledged
  tester. Keep relay output private. `rule_no_pets` stays presentation-only for pilot and
  suspension semantics stay fixed.

## 7. Verification and boundaries

* 2026-12-22, backend: CI ran Pint, PHPStan and PHPUnit on `d00df5b`. PHPUnit was not run
  locally. The staging profile at `21f7471` was rehearsed locally on a disposable PostgreSQL
  16/PostGIS: 19 migrations, catalogue, config/route cache, `/health`, `/ready`, and a
  backup restored into a separate database with identical counts.
* `tool/staging-smoke.py` in the backend passed 46 of 46 checks in 46 s against that release.
  It refuses anything but a `staging` environment on the exact SHA.
* 2026-12-22, Flutter: format and analyze clean, 1,528 tests and 43 goldens passed.
* Device, across the day's builds, against the local API over `adb reverse`, not the shared host: OTP sign-in, restart,
  app update, publish, accept, decline, start, complete, review, cancel, search, request,
  withdraw (offline failure, then retry), automatic token refresh, suspension, sign-out.
* Not verified: root provisioning and peer/HBA on a real server, public TLS, a release-signed
  APK, aborting a trip on the device, a second physical phone.
* No server writes, Cloudflare edits, key creation, production CD or Play changes so far.

## 8. Owner actions and exact next task

**MANUAL USER ACTION REQUIRED** — Use a root shell on the staging server. From a
root-owned copy of the CI-green backend SHA, run the PostGIS APT simulation first. If the
package transaction fits capacity and avoids upgrades/removals, install with
`NEEDRESTART_SUSPEND=1` as in runbook §1, then run
`sudo bash ./ops/bootstrap-root.sh staging`. Report completion without sharing secrets.

**Next bounded task:** once the owner supplies a dedicated VPS, run the production
foundation and the first manual exact-SHA deploy there (runbook §1, §6, §8). If the staging
bootstrap is done first, deploy per §1.2 and run `tool/staging-smoke.py`; the device journey
itself needs no repeat before that.

While staging runs, owner can provision the dedicated VPS and prepare privacy content.
Then manually deploy the pilot with HTTPS and full health/recovery checks. Complete
interactive signing, verify the production-targeted APK on device, record acknowledgement
and invite the first cohort. Wire production dispatch CD after the manual path works.

## 9. Do not repeat and useful commands

Never redo history cleanup, force-push, change Velora identity, read sibling secrets,
modify sibling services, edit Cloudflare, run destructive live restores, or inspect the
December Actions quota unless a run fails for quota. No Redis, Docker, extra proxy or
separate consent flow is needed for this path. Use the existing Git identity and omit AI
attribution. Build Gradle via `/home/fvarli/Desktop/MobileProjects/lunexa-tools/ops/heavy.sh gradle --`
with the workstation memory guard.

```bash
git status -sb
gh run list -R fvarli/ridemate-backend --commit d00df5bb9920e21af1c09c100558064cd5579d81 -L 1
gh run list -R fvarli/ridemate --commit "$(git rev-parse HEAD)" -L 1
dig @1.1.1.1 api.ridemate.ferzendervarli.com A +short
curl -fsS http://127.0.0.1:18083/health          # staging, with tunnel up
curl -fsS http://127.0.0.1:18083/ready
adb reverse tcp:18083 tcp:18083
bash tool/check.sh                             # each repository's own gates
```
