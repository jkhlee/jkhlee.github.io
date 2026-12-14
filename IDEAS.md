# PONG+ — Ideas & Brainstorm (nothing here is built yet)

Written overnight as a "player + designer" pass. Ordered roughly by how much fun-per-effort I think each gives.

---

## 1. Story mode: "Ping's Big Adventure"

**Premise.** Ping is a small ball who has only ever known the Classic Court. One day the court's power flickers and a
glitch spreads across the "Pong-verse". Ping must travel through worlds (each is a map + a boss bot) to fix the Core.

**Structure (8 worlds, ~5 stages each, boss at the end).**
| World | Map | Theme / twist | Boss |
|---|---|---|---|
| 1. Classic Court | Classic | Tutorial-ish. Teaches movement, spin | Bob (comic relief, "I'm not a boss, I'm the janitor") |
| 2. Bumper Boardwalk | Bumpers / Pinball | Fairground; pinball bumpers | Greg (stat-obsessed, shows live stats on screen) |
| 3. Gauntlet Gorge | Gauntlet / Crossfire | Moving walls | Rex |
| 4. Orbit Station | Orbit / Windmill | Space, rotating hazards | Cleo (queen, taunts with royal decrees) |
| 5. Frostbite Fields | Pillars | Frozen paddles are a mechanic; players get Iron Wall | Zara |
| 6. Fortress | Fortress / Maze | Walls and angles | A "wall" boss that mirrors your movement |
| 7. The Event Horizon | Black Hole | Gravity | The Void (phase 1 normal, phase 2 gravity flips) |
| 8. The Core | Custom | Glitch visuals, rules randomise each point | Final boss: "Glitch" (an evil Ping) |

**Mechanics that make it feel like a story, not "more matches":**
- Each stage has an optional **objective** besides winning (win without charging, win with 3 spins, rally of 15, etc.). Stars (1–3) per stage.
- **Ping's dialogue** appears as speech bubbles between points (reuse the bot speech system) and in short visual-novel style cutscenes (3–4 lines, mascot poses already exist: neutral/happy/determined/surprised/cool/sad).
- **Abilities unlock as the story advances** (Ping "learns" dash in world 2, charge in world 3, Supernova in world 7). Gives a reason to replay the tutorial moves.
- **Companions:** beat a boss and they join your "team" as a cosmetic sidekick who cheers from the sidelines and unlocks a passive (Greg: shows ball-speed readout; Cleo: +coins).
- **Story-only rewards:** exclusive skins/trails (e.g. "Hero Ping" ball skin, "Memory" trail) so story gives a reason to exist even for ranked players.
- **Ending:** after the final boss, the player's Ping can pick a "new game+" with harder bots and a mirrored court.

**Art needs (Nano Banana):** 8 world backdrops, 8 boss portraits, ~12 Ping cutscene stills, a world map.

---

## 2. Big gameplay ideas (need real design time)

1. **Roguelike mode — "Pong Run."** Endless chain of matches vs. escalating bots. After each win choose 1 of 3 cards (reuse the Draft cards). Lose = run over. Meta currency = coins. Daily seeded run with a global leaderboard.
2. **Co-op 2v2.** Two paddles per side (online or local). Needs a paddle-collision pass but it's the most requested thing in every Pong remix.
3. **Spectator / replay.** Record inputs (the engine is deterministic enough if we seed the RNG) → shareable replay codes. The new "game-winning replay" is a small step toward this.
4. **Ability loadouts for ranked.** Ranked currently has no cards. A "pick 2 of your unlocked cards before the match" ban/pick phase would make progression matter online.
5. **Rotating mutators** ("Modifier of the day"): Low gravity (balls curve), Mirror controls, Tiny court, Everything is multiball. Gives a daily reason to open the game; reward bonus coins.
6. **Boss rush / survival tower** with bots getting +5% speed per floor and a floor-10 mini boss.
7. **Customisable paddle shape** (rounded, split, hexagon) as cosmetics only.
8. **Seasonal ranked ladder** with a soft reset, season-exclusive emblem and trail.

---

## 3. Power-up balance notes (done / to watch)

Done tonight:
- **Deep Freeze** nerfed hard: 40/50/60% & 1.5–2.5s → **20/25/30% & 0.7–1.1s**, plus a 4s freeze immunity so you can't be chain-frozen. Orb "Freeze" 2.5s → 1.2s with immunity.
- **Iron Wall** (new, rare) answers freeze and halves Sapper.
- **Second Wind** (new, uncommon) is a comeback tool: refresh stamina/dash/charge after conceding.

To watch / candidates:
- **Supernova (8×, 30s cd)**: probably still the best legendary. Consider 6× or a longer arming cooldown if it dominates.
- **Speed Boost stacking** with Afterburn (the "Inferno" synergy) may make rallies unreadable at 3 stacks.
- **Magnetism** pulls incoming balls to the paddle — strong vs. bots that don't use spin. Maybe cap pull strength at stack 3.
- **Ricochet** ghost balls: fun, but check mobile performance with 5 balls.
- **Glass Cannon** feels fair but risky; fine as is.
- **Mimic** is a gamble (can copy nothing useful). Consider "copy your opponent's *highest rarity* card".

More card ideas (not built): *Decoy* (a fake ball appears on the opponent's side), *Gravity Well* (hit bends toward the walls), *Overtime* (extra stamina cap when behind), *Rubber Wall* (ball bounces off your goal edge once per point), *Ping Pal* (a mini-paddle ally that follows the ball for 5s).

---

## 4. Maps (built tonight: Pillar Pit, Windmill, Neon Maze) — next ones

- **Teleporters:** two portals; ball entering one exits the other with the same velocity (needs a small collision hook).
- **Conveyor lanes:** top/bottom bands that push the ball sideways.
- **Shrinking court:** walls creep inward every 10 s.
- **Disco floor:** the arena flashes; during the "red" beat paddles are slowed.
- **Ice rink:** paddles slide with inertia.
- **Moving goals:** the goal opening swings up and down (classic "oh no" moment).
- **Mirror world:** left/right are visually swapped for one player (cosmetic chaos).

## 5. Cosmetics wishlist
- **Skins:** Crystal (faceted), Holographic (angle-based colour), Wooden Bat, Retro Arcade (pixel stripes), Camo, Constellation (stars drawn on the paddle), Animated Flame.
- **Ball skins** (right now only trails exist): beach ball, eyeball, 8-ball, planet, emoji ball. Ball skins for Ping himself would fit the story.
- **Goal explosions** equipped like trails (the new game-winning explosion could have variants: fireworks, black hole collapse, confetti cannon).
- **Victory poses for Ping** shown on the game-over screen.

## 6. Fun / retention features
- **Daily login streak** (built tonight: +30…+90 coins, day 7 cap).
- **Achievement showcase** on the profile + pick a favourite title (exists) + an emblem.
- **Friends list** (store usernames; "join friend" button to skip typing the passkey).
- **Emotes in online matches** (4 quick chat bubbles: GG, Nice!, Oops, Rematch?).
- **Quest chains**: finish all 3 dailies → bonus chest; finish all 4 weeklies → rare card pack.
- **Card packs** in the shop: 3 random cards for coins (with duplicates converting to coins).
- **Clips**: auto-save the replay of the longest rally.

## 7. Quality / tech debt to pay down
- Remove the old (dead) tutorial code and `#screen-tutorial`.
- Split `index.html` into modules (css/js files) — it's 7 000+ lines; a build step isn't needed, just `<script src>` files.
- Add a `?debug` query flag that exposes the Dev overlay on phones.
- Online: move from "host simulates everything" to a lightweight server-authoritative relay if the player count grows; add reconnect support (guest rejoins within 15s).
- Add a tiny automated test harness (Node + jsdom or Playwright) for: scoring, XP maths, save/load, level-up rewards. Tonight's bugs (stale-stats overwrite, coin loss) would have been caught.
- Accessibility: colour-blind palette toggle, larger touch targets option, reduce-motion toggle (disable shake/hitstop/finisher).
- Sound: wire `goal.mp3`; add a small win jingle; give each bot a signature sound.

## 8. Mobile notes
- iPhone Safari's toolbar can't be hidden by a web page. Best fix = **Add to Home Screen** (the game now ships a `manifest.webmanifest` + Apple meta tags, so it opens fullscreen, no browser bar) and a one-time hint tells iPhone players how.
- Android Chrome: the fullscreen API works from a button; could add a ⛶ button to the pause menu.
- Landscape is enforced via the layout; consider a "rotate your phone" overlay in portrait.
