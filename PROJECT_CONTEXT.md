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

## Current open items
- Balance pass: Magnetism, Mimic, Supernova; more maps/cards/skins/trails.
- Story mode is an empty shell ("Ping's Big Adventure"); owner decides what goes in it.
- Untested on real devices: iPhone Safari, real Supabase saves, online play on bad networks.
