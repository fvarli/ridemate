# RideMate — Session Handoff

> Single durable handoff for both repositories. Update this file at every meaningful checkpoint.
> Do not create a parallel handoff.
>
> Flutter: `/home/fvarli/Desktop/MobileProjects/ridemate`
> Backend: `/home/fvarli/Desktop/LaravelProjects/ridemate-backend`
> Last updated: 2026-12-17 (Europe/Istanbul), shared staging and dedicated pilot separation.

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
| Phases 7–9, Android signing, APK, real device | Debug-signed staging APK built and verified. Device and production upload-key checkpoint pending |
| Phases 10–11, privacy gate and pilot | Pending |

## 2. MVP scope and evidence

| Capability | Backend / Flutter | Local staging rehearsal | Remaining |
|---|---|---|---|
| Phone OTP, profile, session | Operator relay on API, sign-in/setup/session refresh/logout in app | Relay, create, rotate and revoke pass; resend cooldown confirmed | Repeat over SSH on shared staging, app restart on device |
| Member data boundaries and suspension | Ownership checks, session revocation and suspended driver hidden from discovery | Unrelated member denied request reads and writes. Suspension revokes, restore returns route to discovery | Verify with separate device sessions |
| Journey lifecycle | Publish once/weekday, list, discover by exact endpoints, request/decide a date, start/complete/abort, private review | Publish → discover → request → accept → start → complete → review passed | Repeat with the staging APK |
| Errors, limits and health | OpenAPI contract, typed client errors, request IDs, rate limits, PostgreSQL/PostGIS readiness | 401/404/422/429, liveness and readiness passed. Full suite covers per-IP thresholds | Device offline/retry and dedicated-host client-IP check |
| Deployment and recovery | Staging and production profiles, least-privilege peer roles and scoped backups | UTF-8 migrations, catalogue, staged config/route cache, dump and disposable restore passed | Root bootstrap, repeat checks on staging, dedicated HTTPS deploy |

A (release blockers): dedicated HTTPS endpoint, device rehearsal, production signing,
and privacy acknowledgement/invite gate. No missing core application feature identified
in the repo review. B (pilot important): repeat the smoke on the shared host, verify
production TLS and recovery, and make an operator available for relays. C (post-pilot):
real SMS, messaging, maps/live location, payments, verification, scoring, and an operator
tool for suspended accounts' pending/active objects. D (stale): fixture-based Home and
Profile descriptions and claims that route creation has no date/time picker. Release
Home/Profile use the API, and route creation has departure controls. Messages is an
honest placeholder; fixture-backed Route Details, Chat, Safety Center, Verification and
Active Trip stay development-only. No extra KVKK consent UI is in scope.

## 3. Canonical Git state and changes

* Flutter: arrived on `9cf171fb2c42ec4c6fae157d762b3d7260c2327d`. The new README and this
  handoff share the current main commit. Use `git rev-parse HEAD` for the handoff's own SHA.
* Backend main: `21f747143a2138f8020cb5fe022aa8320ddcf65c`, private staging and separate
  pilot host. Files: `ops/bootstrap-root.sh`, `docs/pilot-deployment.md`, and
  `docs/decisions/0001-backend-stack.md`.
* Started on clean mains, synchronized to origin, with only main and no open PRs in either
  repository. Backend staging CI run: 50071187557. Use the commands below to verify CI per SHA.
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
* Staging APK `build/app/outputs/flutter-apk/app-debug.apk` was built using the existing
  Android debug signing key. Signature v2 and package confirmed.
  SHA-256 `341d1cf5b690f6f5359436b12fc3791e8d0533cd19764fd91de197d617c701d6`.
  ADB reported no attached device. No physical-device E2E completed. See Flutter README
  for setup and smoke. The debug APK may need uninstalling before installing a pilot APK
  with the same ID and a different certificate, clearing local staging app data.
* Production upload key remains uncreated by this session. At the authorized signing
  checkpoint, owner types password interactively for
  `/home/fvarli/upload-keystores/ridemate_upload.jks`, alias `ridemate_upload`, PKCS12.
  Follow `docs/release/RELEASE_IDENTITY.md`. No Play upload. A signed pilot sideload is
  sufficient for first testers. Velora Play account remains an owner distribution task.
* Before any invite, owner publishes approved privacy/KVKK notice and records the invited
  tester's acknowledgement. Operator relays a passcode only to an invited, acknowledged
  tester. Keep relay output private. `rule_no_pets` stays presentation-only for pilot and
  suspension semantics stay fixed.

## 7. Verification and boundaries

* Backend Pint, PHPStan and PHPUnit passed on a disposable PostgreSQL 16/PostGIS UTF-8
  instance. 1,460 tests and 11,663 assertions. An initial test fixture lacked the `json`
  log channel from `.env.example`. Correcting the fixture resolved the one log test failure.
* Local staging passed 35 live HTTP checks including OTP via the private operator command,
  error shape, cooldown, session rotation/logout, publish/discover/book/complete/review,
  unrelated account denial and suspension/restore. The rehearsal re-ran bootstrap SQL
  with a least-privilege PostgreSQL role, validated migration/catalogue/config caches and
  restored a real test archive into a separate database. Shell syntax passed. Full root
  provisioning and peer/HBA behavior on the actual staging machine remain unverified.
  Earlier smoke turns exposed fixture assumptions (DB driver and slug exposure). Both were
  corrected in the rehearsal. No application behavior was changed.
* Flutter format/analyze/tests passed, 1,519 tests. Staging APK build/signature/identity
  passed. There were no UI changes and goldens were not rerun. No attached Android device.
* No production/staging server writes, migrations against the server, public TLS issuance,
  Cloudflare edits, signing key creation, production CD or Play changes this session.

## 8. Owner actions and exact next task

**MANUAL USER ACTION REQUIRED** — Use a root shell on the staging server. From a
root-owned copy of the CI-green backend SHA, run the PostGIS APT simulation first. If the
package transaction fits capacity and avoids upgrades/removals, install with
`NEEDRESTART_SUSPEND=1` as in runbook §1, then run
`sudo bash ./ops/bootstrap-root.sh staging`. Report completion without sharing secrets.

**Next bounded task:** Manual exact-SHA staging deploy per runbook §1.2, with health,
readiness and a synthetic sign-in through the tunnel. With a connected Android device,
use the already built staging APK and run the end-to-end checks above.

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
gh run list -R fvarli/ridemate-backend --commit 21f747143a2138f8020cb5fe022aa8320ddcf65c -L 1
gh run list -R fvarli/ridemate --commit "$(git rev-parse HEAD)" -L 1
dig @1.1.1.1 api.ridemate.ferzendervarli.com A +short
curl -fsS http://127.0.0.1:18083/health          # staging, with tunnel up
curl -fsS http://127.0.0.1:18083/ready
adb reverse tcp:18083 tcp:18083
bash tool/check.sh                             # each repository's own gates
```
