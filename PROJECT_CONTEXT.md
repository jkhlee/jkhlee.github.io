# PONG+ Advanced Edition — project context

Read this first. The owner is a 14-year-old developer; keep explanations simple and friendly.

## What it is
- One-file HTML5 canvas pong game: `index.html` (~8,000+ lines, 6 `<script>` blocks sharing global scope).
- Hosted free on GitHub Pages from this repo (`jkhlee/jkhlee.github.io`, branch `main`). Pushing to `main` updates the live site in 1–2 minutes.
- Logical canvas 900x580, scaled with CSS. Screens are `.screen` divs shown with `nav('id')`.
- Assets in `assets/` (logo, mascot "Ping" poses, bot avatars, rank badges). `IDEAS.md` = brainstorm only (story mode etc.), not implemented.

## Backend
- Supabase (URL and public anon key are in `index.html`; that is normal). Accounts = email/password with a fake email `username@pongplus.gg`. Table `profiles` (username, stats JSON, achievements).
- Online play = Supabase Realtime broadcast. Host runs the simulation, guest sends inputs. The guest's own paddle is predicted locally (host trusts a rate-limited reported position).
- `admin_setup.sql` (roles owner/co_admin, bans, gifts) and `recovery_setup.sql` (recovery codes, forgot password) must be run once by the owner in the Supabase SQL editor. Admin rights are enforced server-side.
- Saving: stats/prefs are saved per account with a local backup; do not break `loadStats/saveStats/pushProfile`.

## Features that exist
Modes: classic, survival, time attack, last stand, multiball (first to 30), power-up (draft cards), Random mode. Bots: easy/medium/hard/impossible, XP/coins multipliers 3:4:5:10. Levels 1–100 with unlocks, daily login bonus, quests, shop (cards/skins/trails/maps), 5 free starter cards, interactive tutorial with the mascot Ping, ranked + lobbies online, finisher on the winning point, mobile touch controls, admin panel (`~` key for the tuning board).

## Rules for working on this repo
- NEVER put API keys or secrets in `index.html` (public site).
- NEVER run `git add -A` or `git add .`; add specific files (a personal file was once pushed by accident).
- After editing, check JS syntax: extract each `<script>` block and run `node --check`.
- Test in a browser (guest play works without login). Mobile is landscape ~740x360; keep touch controls working.
- Commit message trailer: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`.
- Don't rewrite big sections; make small targeted edits.

## Accounts and login (important)
- Login box accepts `username` or `name@pongplus.gg/.game`. Code tries `@pongplus.gg` first, then `@pongplus.game` (older accounts such as `1st_acc_jacob_lee` use `.game`).
- Owner/admin = ONLY the account `1st_Acc_Jacob_Lee` (role `owner` in table `admin_flags`). Others can be made co-admin from the admin panel.
- If the owner is locked out: reset the password in the Supabase SQL editor with `update auth.users set encrypted_password = extensions.crypt('NEWPASSWORD', extensions.gen_salt('bf', 10)) where email = '1st_acc_jacob_lee@pongplus.game';` (do not store the password in the repo).
- Server log at Supabase > Logs > Auth shows why logins fail (the `referer` field shows which page sent them).

## Admin system
- Client: `admin-script` block at the end of `index.html`. Gold 🛡️ button (top-left, every screen, staff only) opens the admin panel; the backtick key opens the tuning board (dev board). Panel: ME tab (infinite coins = 999,999 via `ADMIN_INF`, max level 100, unlock all, add coins/XP, cheats, tuning board button) and PLAYERS tab (find, gift, ban, tuning feature, co-admin).
- Server: `admin_setup.sql` creates `admin_flags`, `admin_gifts` and the RPCs; `supabase_fixes.sql` has the extra grants/backfill. The game reads its own `admin_flags` row at login (retries if it fails).
- SQL notes: `recovery_setup.sql` is installed except `admin_reset_password` (the owner's reset-any-password button) which still needs running.

## Working from a phone
- A new chat only knows this file plus the repo code. It cannot run SQL in Supabase or test in a browser; database changes (anything in the `.sql` files) must be pasted into the Supabase SQL editor by the owner at a computer.
- Code-only changes (bugs, balance, UI) work fine: edit `index.html`, syntax-check, commit specific files, push.

## Mobile controls
- Left slide zone moves the paddle, double-tap = dash, ⚡ = charge shot, ⏸ = pause, 🚀 Turbo and 💥 Supernova buttons appear in power-up matches when the matching card is owned (keys D and E on a keyboard). Real-device testing is still missing.

## Audio
- `music.mp3` loops via an `<audio>` element; unlocked on the first tap; a watchdog restarts it if the browser pauses it.

## Current open items
- Balance pass: Magnetism, Mimic, Supernova; more maps/cards/skins/trails.
- Story mode is an empty shell ("Ping's Big Adventure"); owner decides what goes in it.
- Untested on real devices: iPhone Safari, real Supabase saves, online play on bad networks.
- Optional idea: real-email password reset (Brevo + Supabase vault key, never put the key in the repo). Not built; ask the owner first.
- Possible "low graphics" mode if the FPS readout is low on school computers.
