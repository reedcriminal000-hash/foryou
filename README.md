# Hype Play - Android (source project)

1:1 mobile copy of the Hype Play PC app (v15 + the update with queue, saves, FREE plans, inbox). Kotlin + Jetpack Compose, Moonlight embedded as the `:moonlight` module (GPLv3).
**Status: written without a compiler. It has NOT been built or run.** Expect to fix a few compile errors on the first build.

## Build
Windows: double-click `build.bat` (needs Android Studio + Git; it fetches Moonlight core, builds, and writes `dist\HypePlay.apk`).

1. Android Studio (Ladybug+), JDK 17, SDK 35, NDK 27.2.12479018.
2. `./scripts/fetch_native_deps.sh` (downloads `moonlight-common-c`, empty in the Moonlight zip).
3. Optional `local.properties`: `SUPABASE_URL=...` / `SUPABASE_KEY=...` (defaults are the PC app's public publishable values). Never put a service key here.
4. Push: put your Firebase `google-services.json` in `app/` (skipped if absent).
5. Gradle wrapper: open in Android Studio (it creates it) or `gradle wrapper --gradle-version 8.9`. Then `assembleDebug`/`assembleRelease`. A GitHub Actions workflow is in `.github/workflows/build-apk.yml`.

## Supabase (same database as the PC app)
- Run PC files 001-031 as before (copies in `supabase/pc_database/`). The ONLY new file is `supabase/migrations/032_notifications.sql`.
- Edge function `supabase/functions/send-push` (FCM HTTP v1). Secrets: `FCM_SERVICE_ACCOUNT`, `WEBHOOK_SECRET`. Database Webhook: INSERT on `public.notifications` -> `send-push` with header `x-webhook-secret`.
- pg_cron: `select cron.schedule('hype-your-turn','* * * * *','select public.notify_turns()');` and `select cron.schedule('hype-expiring','0 9 * * *','select public.notify_expiring_passes()');`
- Owner: sign in with the owner e-mail; admin pages are enforced by RLS.

## What is ported
Game status Enable / Coming Soon / Disable (database 031), splash, license, login (video), Store, Game detail, My Sessions (+ Session ended), Plans (Game Pass / Membership, FREE plans), UPI payment (QR), Payment history, Redeem, Messages inbox with gift cards, Speed test, Stats, Settings (ready check, account, stream quality, controls), notifications, queue ("you are number N"), per-player save wait, auto-reconnect, owner pages: Dashboard, Games, Payments, Plans & Offers, Redeem Codes (+send), PIN requests (Sunshine auto-approve), Users (+details, suspend, message), Server Settings.
Portrait everywhere; only the live stream (`StreamActivity`) is landscape, and it returns to My Sessions when it ends.

## Known gaps
- Server ON/OFF (starting Sunshine/Tailscale/ViGEm) is Windows-only: the phone shows the status; use the PC app to switch it.
- Supabase Realtime websocket is not written: the bell/inbox refresh on events, every 30 s, and by push.
- The owner's Sunshine address must be reachable from the phone (e.g. Tailscale).
- Moonlight library conversion, versions and the reflection used on `Game` are unverified.
