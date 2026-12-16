# RideMate — Session Handoff

> Durable handoff for the next engineering session (human or AI). Update this file at the end of
> every meaningful session; do not create a second handoff document. Covers **both** repositories:
>
> * Flutter: `/home/fvarli/Desktop/MobileProjects/ridemate` (this repo)
> * Backend: `/home/fvarli/Desktop/LaravelProjects/ridemate-backend`
>
> **Last updated:** 2026-12-16 (Europe/Istanbul) — session: pilot inventory and database foundation (Phase 5).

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
| 4 | Velora release identity | **DONE** |
| 5 | Pilot server infrastructure | **CURRENT — inventory complete, web isolation decision pending** |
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

## 4. Git SHAs

| Repo | main |
|---|---|
| Flutter | Arrived at `fdeb512caaec3808e7f76df9c28b1c5ce8f4fbbe`. The current head is this handoff commit, available via `git rev-parse HEAD`. |
| Backend | Arrived at `92ee5e613625c2a1eff9084c8e136ffcf832aac8`. See Phase 5 evidence below for the foundation commit. |

At preflight, both worktrees were clean and both remotes had only `main`, with no open PRs.

## 5. Server facts — observed 2026-12-16

* Pilot host `68.183.70.30`, Ubuntu **24.04.5 LTS**, nginx **1.24.0**, PostgreSQL **16.16**
  (cluster `16/main` online, TCP **loopback only** on port 5432). The PostGIS package is absent
  and a 3.4.2 candidate is available. The APT dry run proposed 46 new
  packages, zero upgrades and zero removals. Ubuntu needrestart is installed. No RideMate OS accounts, application directory, enabled
  vhost or backup helper were found. PostgreSQL RideMate database and role existence require
  owner read access to the catalogs. The generic deployment role has no PostgreSQL peer access.
* Memory snapshot: 1967 MiB total, 674 MiB available, 970 of 1023 MiB swap in use. Disk: 3.5 GiB
  free, 86% used. Budget for a small on-demand FPM pool and check headroom before package
  installation or builds. Do workstation builds away from this server.
* PHP 8.4 FPM is active with the default and GiftLab staging pool files. Its FPM module entries
  include PDO PostgreSQL, XML, mbstring, curl, intl, bcmath, zip and opcache. Nginx workers and
  existing PHP 8.3 and 8.4 workers run as **www-data**. A socket permission granting that identity
  direct FastCGI access also grants it to sibling PHP workers. The pool's own worker user alone
  does not provide that boundary.
* TCP 22, 80 and 443 listen on both IP families. SSH, HTTP and the TLS listener were reached
  externally. UFW and the Certbot timer are active. Deploy cannot inspect UFW policy or the
  certificate inventory; use a targeted owner check for those. Certbot and its nginx plugin
  are installed (2.9 series). Existing backup helper names were observed only.
* Public resolver 1.1.1.1 returned `api.ridemate.ferzendervarli.com A 68.183.70.30`, consistent
  with DNS-only routing. HTTP returned 421 and TLS rejected the name. No Cloudflare action is
  currently needed. The owner remains responsible for DNS. Keep `RIDEMATE_TRUSTED_PROXIES` unset
  with the direct public topology.
* Generic `deploy` has only pre-existing sibling actions and a shared PHP-FPM reload in its
  noninteractive sudo list. RideMate root tasks are owner-run. Inventory was read-only.
  No sibling credentials or configuration values were collected.

## 6. Deployment status

The API is pre-deploy. Backend `docs/pilot-deployment.md` has the database and account
foundation steps. `ops/bootstrap-root.sh` prepares the app directory, accounts, scoped
PostgreSQL peer authentication, PostGIS and an argument-free root backup helper. Initial backup
readability is checked by the script. It requires owner execution and the PostGIS package.
Web activation and SSH-key provisioning are pending. The app remains off the host until its
FastCGI socket boundary is verified. Keep the existing manual-deploy-first sequence.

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

## 10. Known blockers

* Select an isolated web path. The shared host's nginx and sibling PHP worker identities
  overlap. A dedicated host preserves the existing direct HTTPS design. Reusing the shared
  host safely needs approval to change the isolation design.
* The owner runs reviewed root bootstrap after the host decision. Review the proposed
  PostgreSQL PostGIS package installation first and avoid any shared-service restart.
* Release key creation requires the owner's interactive password entry. Velora Play setup
  is needed for Play distribution. A signed sideload can prove device E2E first.
* Publish the privacy/KVKK notice and record acknowledgement before issuing tester invites.

## 11. Risks

* The shared host's swap use and free disk constrain builds, PHP workers and backup retention.
* Ensure the deploy identity is scoped to RideMate. Run database-related Artisan commands
  as the RideMate runtime user under peer auth. Keep OTP relay files private.
* The public first deploy remains manual. Build deployment automation only after health,
  readiness, backup and authentication work on the selected host.

## 12. Phase 5 session evidence

* Reviewed the handoff and production runbook, verified the branch/PR state, and inventoried
  the host using the existing `deploy` SSH identity. Confirmed public DNS and HTTP/TLS behavior.
* Prepared the database/account foundation and documented the Unix-socket peer settings.
  The bootstrap validates PostgreSQL HBA rules and reloads configuration only when needed.
  Its backup helper is fixed to the RideMate database, with no arguments and a private destination.
* No root execution, deployment, migration, TLS issuance, CD work, signing, or Play upload.
* Backend Pint, PHPStan and PHPUnit passed against a disposable PostgreSQL 16/PostGIS
  UTF-8 cluster (1460 tests, 11663 assertions). The first run used SQL_ASCII and failed one
  80-character name test. UTF-8 resolved it without source changes. The bootstrap and helper
  passed shell syntax checks. HBA syntax, rerun of database SQL, schema creation as the app role
  and archive listing passed locally. Full root execution and live restore remain pending.
* Backend files: `ops/bootstrap-root.sh`, `docs/pilot-deployment.md`.
  Flutter file: this handoff. Backend foundation commit `595ab9fa74f596bc7c246f2603d0d5b75bcf4ca2` was pushed to
  `origin/main`. Flutter handoff is documentation-only. For GitHub outcomes, use the
  `gh run list` commands below filtered by the current head.

## 13. Previous verification — Phase 4

* Dart format and `./tool/check.sh` passed. Flutter analyzer clean, 1519 tests passed.
* Debug APK built. Package and launchable activity confirmed under `com.velora.ridemate`.

## 14. Exact next task

Choose the nginx-to-PHP isolation boundary and finish the reviewed web bootstrap for the
selected host. Prove that sibling runtimes cannot connect to RideMate's FastCGI socket before
exposing it. On the current shared server, the owner can run targeted read-only queries for
RideMate database and role existence, the relevant 22/80/443 UFW rules, and the RideMate
certificate lineage. Avoid collecting sibling application settings or credentials.

## 15. After the boundary decision

1. Owner reviews the PostGIS install and runs the foundation script. Verify scoped database
   access and backups. Bring up the restricted SSH key, FPM and HTTP site, validate nginx and
   FPM, then obtain TLS after DNS and HTTP checks pass.
2. Deploy the reviewed exact SHA by hand. Seed the pilot catalogue, verify health, readiness,
   migration state, sync queue, unset trusted proxies, rate limits (50/50/100), operator relay
   and a disposable backup restore. Then implement exact-SHA CD.
3. Owner creates the upload key interactively. Build and verify a signed APK on a real device,
   exercise invited sign-in and tenant workflows, publish the notice, then invite testers.

## 16. Do not repeat

History cleanup or force-pushing, the Velora identity migration, Cloudflare changes via tools,
or quota investigation before 2027-01-01 without an actual quota failure. Do not create
an Android signing key during server bootstrap or use the sibling deployment account for
RideMate.

## 17. Useful commands

```bash
git -C /home/fvarli/Desktop/MobileProjects/ridemate log --oneline -3
git -C /home/fvarli/Desktop/LaravelProjects/ridemate-backend log --oneline -3
gh run list -R "$(git -C /home/fvarli/Desktop/MobileProjects/ridemate remote get-url origin | sed 's#.*github.com[:/]##;s#\.git$##')" -L 3
gh run list -R fvarli/ridemate-backend -c 595ab9fa74f596bc7c246f2603d0d5b75bcf4ca2 -L 1
dig @1.1.1.1 api.ridemate.ferzendervarli.com A +short
curl -sSI http://api.ridemate.ferzendervarli.com/health
curl -fsS https://api.ridemate.ferzendervarli.com/ready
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
* Backend runbook's earlier missing DNS observation — superseded by the Phase 5 public A lookup.
* Host layout in runbook §1.1 is "to confirm", not observed.
