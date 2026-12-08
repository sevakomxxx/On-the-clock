# On the Clock: development plan

**Status:** v0.4 is playable (2026-12-08)
**Deadline:** April–May 2027
**Time budget:** 3–6 h/week

**Versions so far:**
- **0.1** (Sep 2026): the first main menu
- **0.2** (Nov 2026): the first playable version (clock, map, one heist)
- **0.3 + 0.4** (Dec 2026): hunger, sleep, food, weekly debt, save slots, three heists

---

## v0.4: what's in the game now

| Feature | Requirement |
|---|---|
| Main menu: New game / Continue / Options / Quit | P1.1 |
| Options: master, music and sound-effect volume, fullscreen. Saved between sessions | P1.1 |
| Clock: time only moves when you act. Shows day, weekday and part of the day, and the map gets darker at night | P1.2 |
| City map (placeholder drawing) with 6 places. Walking costs time based on distance | P1.2 |
| **Hunger:** rises 1 per hour (Full → Okay → Hungry I–III). Each hungry level makes the green zone 12% smaller | P1.2 |
| **Sleep:** sleep at home for 4–12 h. Each sleep adds (8 − hours slept) to your sleep debt, so longer sleep pays it back (Rested → Okay → Tired I–III). After 16 h awake, every extra hour adds debt. 4 h past Tired III you collapse and sleep 10 h where you are. Each tired level makes the needle 10% faster and every action 15% slower | P1.2 |
| **Food:** groceries are cheap but you cook them at home (small/normal/big meal: 30 min / 1 h / 2 h). The burek stand is faster but more expensive. Shops have opening hours | P1.2 |
| **Weekly debt:** pay 350 / 700 / 1100 / 1600 din on each of the 4 Sundays at 20:00. Can't pay = game over. Pay all four = end screen | P1.2 |
| **Saving:** after every sleep you pick one of 50 slots (empty or overwrite). Continue lists your saves, newest first | P1.1 |
| **Three easy heists**, all using the timing bar: pickpocketing at the Market, grabbing from the Kiosk till (1 try, big money), and pickpocketing commuters at the Bus station (4 small tries). Each one gets harder the more you do it, and calms down by one step every day | P1.3 |
| Pause menu (Esc): Resume / Options / Quit to main menu | P1.1 |

## How the code is organized

| File | What it does |
|---|---|
| `scripts/autoload/game_clock.gd` | **GameClock** (global). In-game time: `advance(minutes)`, day, week, weekday, part of day |
| `scripts/autoload/needs.gd` | **Needs** (global). Hunger, sleep debt, collapsing, and how they make heists harder |
| `scripts/autoload/game_state.gd` | **GameState** (global). Money, groceries, location, heist wariness, weekly debt, stats |
| `scripts/autoload/save_system.gd` | **SaveSystem** (global). 50 save slots as JSON files in `user://saves/` |
| `scripts/autoload/settings.gd` | **Settings** (global). Volume and fullscreen, saved to `user://settings.cfg` |
| `scripts/food.gd` | **Food**: meal sizes, prices and cooking times. Change the numbers here to rebalance food |
| `Main menu.tscn` / `main_menu.gd` | Start screen |
| `options.tscn` / `options.gd` | Options overlay, used by both the main menu and the pause menu |
| `Game.tscn` / `scripts/game.gd` | Game screen. Every action ends in `_after_action()`, which handles collapsing, payday and saving after sleep |
| `scripts/hud.gd` | Top bar: clock, debt, hunger, sleep, money |
| `scripts/location_panel.gd` | Right panel: what you can do at a place (cook, sleep, buy food, heists) |
| `scenes/map_location.tscn` / `scripts/map_location.gd` | One clickable place on the map: its kind (home, grocery, food stand, other), opening hours and heists |
| `scripts/heist_data.gd` + `data/heists/*.tres` | **HeistData**: one file per heist (hours, loot, difficulty, texts) |
| `scenes/heists/timing_bar_minigame.tscn` + `scripts/timing_bar*.gd` | The timing-bar minigame |
| `scenes/ui/message_popup.tscn` | Popups: payday, collapse, game over, end screen |
| `scenes/ui/save_slots.tscn` | The save list (saving after sleep, and loading from Continue) |
| `scripts/city_map_placeholder.gd` | Draws the temporary city. Replace it with a `TextureRect` when the real art is done |
| `assets/ui/theme.tres` | Colors and styles for all buttons and panels |

**Add a heist:** FileSystem → right-click `data/heists` → New Resource → HeistData. Fill in the fields, then in `Game.tscn` select a place and add the heist to its **Heists** list.

**Add a place:** in `Game.tscn`, duplicate a node under `Map/Locations`, move it, and change Id, Display Name, Description, Icon, Kind and opening hours in the Inspector.

---

## Roadmap

| Version | Weeks | Focus |
|---|---|---|
| ✅ v0.1 | Sep 2026 | First main menu |
| ✅ v0.2 | Nov 2026 | Menus, clock, map, 1 heist |
| ✅ v0.3 | Dec 8 | Hunger, sleep, food |
| ✅ v0.4 | Dec 8 | Weekly debt, save slots, more easy heists |
| v0.5 | Dec 14 – Jan 24 (incl. Christmas break) | Items, shop, hard heists |
| v0.6 | Jan 25 – Mar 7 | Story, sister, morality, endings |
| v0.7 | Mar 8 – Apr 4 | Your art, sound, playtests, balance |
| Final | Apr 5 – May | Feature freeze, report, presentation |

### ✅ v0.3: Hunger, sleep and food (P1.2)
- [x] Hunger and sleep debt, tracked by the **Needs** autoload
- [x] Hunger levels: 0–4 h full, 4–7 okay, 7–10 hungry I, 10–14 hungry II, 14+ hungry III
- [x] Sleep debt: each sleep adds (8 − hours slept), and hours over 8 pay it back. Levels: 0 rested, under 2 okay, 2–4 tired I, 4–6 tired II, 6+ tired III
- [x] Staying awake: after 16 h awake, every extra hour adds 1 h of debt. At 10 h of debt (4 h past Tired III) you collapse and sleep 10 h where you are
- [x] Home: sleep 4/6/8/10/12 h, and cook small/normal/big meals from groceries
- [x] Grocery store (cheap) and burek stand (ready-made, faster, more expensive)
- [x] Effects: hunger shrinks the green zone, tiredness speeds up the needle and makes actions take longer
- [x] HUD: hunger and sleep indicators
- [x] Shops and heists have opening hours

### ✅ v0.4: Weekly debt, saving, more easy heists (P1.2, P1.3)
- [x] Weekly quota every Sunday at 20:00 (350 / 700 / 1100 / 1600 din) over 4 weeks
- [x] HUD: "Week 1 of 4: pay 350 din", plus the time left until Sunday 20:00 (red while you can't afford it)
- [x] Payday popup. If you can't pay, it's game over right away
- [x] Game over screen and end-of-month screen with stats
- [x] Save after every sleep into one of 50 slots. **Continue** lists all saves, newest first
- [x] 2 more easy heists: the Kiosk till and the Bus station (just new `.tres` files)
- [x] Wariness calms down by 1 every day, so switching between places pays off
- [ ] **First balance pass.** The quota numbers are a first guess and nobody has played a full month yet

### v0.5: Items, shop, hard heists (P1.3, P2.1)
- [ ] `ItemData` resource and an inventory in GameState
- [ ] Item shop: **pick-up** (walk there) or **delivery** (common items arrive in a few hours, rare items the next day)
- [ ] Items unlock hard heists or make easy ones easier
- [ ] 2 hard heists: need items, take 2–5 h, max 1 per day, pay a lot, and chain several different minigames
- [ ] New minigames, for example lock picking, remembering an alarm code, and cracking a safe dial
- [ ] World consequence: rob the same shop too often and it goes bankrupt, so you can't buy food there anymore

### v0.6: Story, sister, morality (P2.2, P2.3)
- [ ] Dialogue system using the visual-novel GUI assets (text box, name box, choice buttons), with dialogue text stored in data files
- [ ] Intro: the father dies and the debt passes to you and your sister
- [ ] Sister: spending time with her costs hours and raises her trust
- [ ] Reflection: inner-monologue choices that show regret (or not) and move morality
- [ ] TV news at home shows the results of your robberies, with response choices
- [ ] Endings, decided at the end of week 4. The bad ending (sister leaves) should be easy to reach
- [ ] You write the story text. Placeholders until then

### v0.7: Art, sound, balance (P2.1, P2.4, P3)
- [ ] Your top-down city background replaces the placeholder, and character art goes into the dialogues
- [ ] Music for different situations, plus sound effects (P3.1)
- [ ] Playtests with classmates and a balance pass (P2.1 says others must test it)
- [ ] Optional: Swedish, Russian and Spanish translations (P3.2)

### Final: freeze and report
- [ ] Feature freeze: only bug fixes
- [ ] Report sections 6–8 and the English summary
- [ ] Presentation and exam prep (know each system in the table above)
- [ ] All along: weekly logbook and the AI-use documentation the course requires

---

## Decided so far
- UI-based game: a city map seen from above, with clickable icons
- Time passes only when you act
- The sleep-debt model and the small/normal/big meals above
- Staying awake too long: tired after 16 h awake, collapse 4 h past Tired III
- Missing a weekly payment = game over right away
- Saving: after every sleep, into one of 50 slots. No manual saving
- All text in English first
- Easy heists: the same timing bar with different numbers, harder each time, calming down daily, and your score decides the loot

## Open questions (decide before the version that needs them)
- **Balance:** are 350 / 700 / 1100 / 1600 din fair? Play a full month, or let classmates try it.
- **v0.5:** Are items kept or used up? Can you get caught by the police when a heist fails?
- **v0.6:** Is morality visible or hidden? How many endings? What does time with your sister give you besides trust?
- **General:**
  - The planning doc mentions "classes". Do you mean character classes, skills, or nothing?
  - Where are the non-Kenney assets from? You need this for the credits in the report.
  - Forward+ or Compatibility renderer? Compatibility is lighter on a school computer.

## Housekeeping
- **Godot editor:** if files change outside the editor (for example when Claude edits them), use **Project → Reload Current Project** before saving anything. Otherwise the editor can overwrite the new files with its old copies.
- **Which folder:** work in `Documents\On-the-clock\on-the-clock` (the git folder). `Documents\on-the-clock-main` is an old copy from before Git was set up.
- **GitHub:** this folder is a clone of `sevakomxxx/On-the-clock`, and the game lives in its `on-the-clock/` subfolder. Run `git pull` before you start working and `git push` when you're done, so home and school stay in sync.
- **Asset pack:** only the assets the game uses are in the repo. The full pack is `Assets.zip` in your Downloads folder.
