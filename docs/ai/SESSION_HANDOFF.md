# RideMate — Session Handoff

> The single durable handoff for both repositories. Replace stale text; do not append to it and
> do not create a second handoff.
>
> Flutter: `/home/fvarli/Desktop/MobileProjects/ridemate`
> Backend: `/home/fvarli/Desktop/LaravelProjects/ridemate-backend`
> Last updated: 2026-12-22 (Europe/Istanbul)

## 1. Where we are

Goal: 5–20 invited İstanbul testers on a private pilot. **The code is ready. No server, signing
key or approved privacy notice exists yet, and all three need the owner.**

| Area | State |
|---|---|
| Application code, both repositories | Complete for the pilot |
| Member journey on a real phone | Passed 2026-12-22, debug build, local staging-profile API |
| Production server | **None. Nothing has ever been deployed to production** |
| Production install scripts | Written and rehearsed in a throwaway Ubuntu 24.04 container |
| DNS / TLS | Record still points at the shared development host. No certificate |
| Release signing | Mechanism ready and fail-closed. Key not created |
| Privacy / KVKK | Draft for review exists. Not approved, not published; both URLs answer 404 |
| Automated deployment | Deferred until the first manual production deploy succeeds |

## 2. Blockers to the first tester

1. **Dedicated server** (owner). Everything about HTTPS waits for it.
2. **Approved and published privacy notice**, with a private acknowledgement list (owner/legal).
3. **Upload key** (owner types the password), then the signed APK.

1, 2 and 3 are independent and can run in parallel.

## 3. Owner actions

### 3.1 Provide the server

* Order a VPS: **Ubuntu 24.04 LTS, 2 vCPU, 2 GB RAM minimum (4 GB is comfortable), 25 GB SSD or
  more, public IPv4**. It must be new and used only for RideMate.
* Provider firewall: inbound TCP 22, 80 and 443 only.
* Make a key for this server: `ssh-keygen -t ed25519 -f ~/.ssh/ridemate_vps`. Paste the content of
  `~/.ssh/ridemate_vps.pub` into the order form. Never send the file without `.pub`, or a password.
* In the provider's web console run `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
* Report: IPv4, SSH user name, that fingerprint, the provider and the country (the privacy notice
  needs the last two). **Do not change DNS yet.**
* Then the agent follows runbook §1 from the inventory step.

### 3.2 Create the signing key

Commands, `key.properties` and backup: `docs/release/RELEASE_IDENTITY.md`, *Creating the upload
key*. Run them in your own terminal, not through an agent: keytool asks for the password.
Report only "key created and backed up".

### 3.3 Approve the privacy notice

`docs/release/PRIVACY_NOTICE_DRAFT.md`: §2 lists the decisions, §3 is the Turkish working text.
Publish only the approved text.

### 3.4 DNS, only when the agent says the new server answers

Cloudflare → `ferzendervarli.com` → DNS → edit the **A** record `api.ridemate` → new IPv4, proxy
**off** (grey cloud). Delete an AAAA record of that name if there is one.

## 4. Next executable step

**When the server exists:** backend `docs/pilot-deployment.md` §1, steps 1–9, ending with the HTTP
vhost answering at the new address. Deploy application SHA
`d00df5bb9920e21af1c09c100558064cd5579d81`. Take the `ops/` scripts from the CI-green `main` commit
`9eeb245c7f42572493c7989fa55ab66cef2ce8a7`; that SHA differs because the scripts are newer than the application code.

After that, in order: DNS (3.4) → TLS → `ops/preflight.sh deployed` → disposable restore → relayed
sign-in → signed APK (3.2) → gap tests (§6) → notice live and acknowledged → first tester.

## 5. Git and evidence

* Both repositories: only `main`, no open PRs. Never write "the current SHA" of this file here.
* Flutter code: `3774cf4bbe0f4854f10f775fcb5b91a2918fdf9a`. 1,530 tests and 43 goldens passed
  locally on 2026-12-22.
  * New on 2026-12-22: a cancelled journey no longer offers Start; Android backup is off, so the
    session credential cannot reach a cloud backup.
* Backend application code: `d00df5bb9920e21af1c09c100558064cd5579d81`, CI run 51004464029 green.
  Later commits add only `ops/` and `docs/`; `9eeb245` is green, CI run 51030289025.
* Rehearsal, 2026-12-22, clean Ubuntu 24.04 container with 1.8 GB RAM: packages, both bootstrap
  scripts, deploy of `d00df5b`, rollback to `21f7471` and forward again, certbot's nginx installer
  with a throwaway certificate, OTP request → relay → verify → `/me`, backup and restore into a
  disposable database. `preflight.sh deployed` ended at 0 outstanding, and failed as it should
  when the host was deliberately broken. Limits: systemd was a shim, and there was no real
  network, public DNS or Let's Encrypt certificate.
* Staging smoke (`tool/staging-smoke.py`), 2026-12-22, local host: 46 of 46.
* Phone, 2026-12-22, OPPO CPH2021, Android 11, over `adb reverse` to the local API: sign-in,
  restart, app update, publish, search, request, accept, decline, withdraw (offline, then retry),
  start, complete, review, cancel, token refresh, suspension, sign-out. Debug APK from `5e14963`,
  SHA-256 `3c3887ca2a2cd452d01ce5ecd5f2adead175da39e2b36c79653903e92f35e5c5`.
* Release build, 2026-12-22, from the `3774cf4` code with the production API address: builds in
  release mode, address present, package `com.velora.ridemate`, `0.1.0` (1), not debuggable, backup
  off, internet the only ordinary permission. It is **unsigned on purpose** and cannot be installed;
  the signed build has never run on a phone.
* CI on `3774cf4`: run 51030029209 green, including the debug APK job.
* DNS, 2026-12-22 via 1.1.1.1: `api.ridemate.ferzendervarli.com` → `68.183.70.30`, the shared
  development host. HTTP answers 421 and HTTPS fails. That is expected until 3.4.

## 6. Tests still to run

Only these. Do not repeat the full journey.

| Test | Needs | Pass when |
|---|---|---|
| Signed APK | Key | `apksigner` verifies, fingerprint equals the key's, package `com.velora.ridemate`, not debuggable. Uninstall the debug app first |
| Production HTTPS from the phone | Server, signed APK | On mobile data: sign in, close and reopen the app, still signed in |
| Two phones | Server, two invited numbers | A publishes, B finds and requests, A accepts, B sees it. A starts and completes, and both can review |
| Abort | Same session | A starts a second journey and aborts it. Both phones show "Yarıda bırakıldı", and neither offers Start |
| Client address | Same session | The nginx access log shows the phone's own public address |

## 7. Pilot facts to remember

* Members cannot message or call each other in the app and never see phone numbers. The operator
  arranges the exact meeting point, using `ridemate:journey:participants`.
* Only five places exist: Ataşehir Palladium, İTÜ Ayazağa, Kadıköy İskele, Levent Metro and Maslak
  Oto Sanayi. Search matches exact places, so invite people who really travel between them.
* Sign-in codes last 5 minutes and are relayed by hand, so an operator must be available.
* A cold start without network shows the sign-in screen but keeps the session. Tell testers to
  reconnect and reopen the app, not to request a new code.
* There is no account deletion tool, no scheduled or off-host backup, and no monitoring. The first
  two are owner decisions in the privacy draft and runbook §9.
* `RIDEMATE_TRUSTED_PROXIES` stays unset while DNS is not proxied.
* Fixture-backed Route Details, Chat, Safety Center, Verification and Active Trip are
  development-only. Messages is a plain placeholder.
* After the pilot: real SMS, messaging, maps, payments, verification, tools for a suspended
  member's open requests.

## 8. Completed / do not repeat

* Full repository audits, history cleanup, the Velora identity change, the complete device journey,
  the local staging rehearsal and the container rehearsal are done.
* Shared-host staging is **optional** and not needed for production. Do not ask the owner for it.
* Never: force-push, add AI attribution, read sibling secrets, touch sibling services, put pilot
  data on the shared host, run `migrate:fresh` or a live restore, commit a key.
* Do not look at the Actions quota before 2027-01-01 unless a run fails because of it.
* No Docker, Redis or gateway in RideMate. The container was a local test rig and was deleted.

## 9. Commands

```bash
export PATH=/home/fvarli/dev/flutter/bin:$PATH      # flutter and dart are not on PATH
bash tool/check.sh                                  # each repository's own gate
gh run list -R fvarli/ridemate --commit "$(git rev-parse HEAD)" -L 1
/home/fvarli/Desktop/MobileProjects/lunexa-tools/ops/heavy.sh gradle -- <build>   # needs 3 GB free
```

The workstation is short of memory. If tests die with "Dart compiler exited unexpectedly",
`earlyoom` killed the compiler: run two shards in separate copies when no Gradle build is running.

## 10. History (2026-12-17 to 2026-12-22)

* Shared host `68.183.70.30`, inspected read-only on 2026-12-17: about 594 MiB RAM available,
  3.4 GiB disk free, sibling apps run as nginx's own user. That is why it cannot hold pilot data.
  Nothing of RideMate was ever installed there. Optional staging there: runbook §1.2.
* Device-run fixes (`2867103`, `a874e09`, `5e14963`): seat-request commands no longer reported as
  failed, Home refreshes after changes, a published draft clears, the date fits a narrow phone.
