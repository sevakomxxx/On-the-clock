# On the Clock: development plan

**Status:** v0.2 is playable (2026-11-01)
**Deadline:** April–May 2027
**Time budget:** 3–6 h/week, roughly 110 hours until the end of April

**Versions so far:**
- **0.1** (Sep 2026): the first main menu
- **0.2** (Nov 2026): the first playable version, described below

---

## v0.2: what's in the game now

| Feature | Requirement |
|---|---|
| Main menu: Start / Options / Quit | P1.1 |
| Options: master, music and sound-effect volume, fullscreen. Saved between sessions | P1.1 |
| Clock: time only moves when you act (walking, heists, waiting). Shows day, weekday, and 6 parts of the day with your pixel icons. The map gets darker at night | P1.2 |
| City map (placeholder drawing) with Home and Market. Walking costs time based on distance | P1.2 |
| Pickpocketing at the Market, 08:00–20:00: timing-bar minigame, up to 3 marks at 30 min each. A perfect hit gives ×1.5 loot, and a miss means you're noticed and the heist ends. Every run makes it harder (faster needle, smaller zone) | P1.3 (1 of "several ways") |
| Pause menu (Esc): Resume / Options / Quit to main menu | P1.1 |

## How the code is organized

| File | What it does |
|---|---|
| `scripts/autoload/game_clock.gd` | **GameClock** (global). In-game time: `advance(minutes)`, day, weekday, part of day |
| `scripts/autoload/game_state.gd` | **GameState** (global). Money, current location, how many times each heist was done |
| `scripts/autoload/settings.gd` | **Settings** (global). Volume and fullscreen, saved to `user://settings.cfg` |
| `Main menu.tscn` / `main_menu.gd` | Start screen |
| `options.tscn` / `options.gd` | Options overlay, used by both the main menu and the pause menu |
| `Game.tscn` / `scripts/game.gd` | Game screen: map, walking, starting heists, toasts |
| `scripts/hud.gd` | Top bar: clock, day, money |
| `scripts/location_panel.gd` | Right panel: what you can do at a location |
| `scenes/map_location.tscn` / `scripts/map_location.gd` | One clickable place on the map |
| `scripts/heist_data.gd` + `data/heists/*.tres` | **HeistData**: one file per heist (times, loot, difficulty) |
| `scenes/heists/timing_bar_minigame.tscn` + `scripts/timing_bar*.gd` | The timing-bar minigame |
| `scripts/city_map_placeholder.gd` | Draws the temporary city. Replace it with a `TextureRect` when the real art is done |
| `assets/ui/theme.tres` | Colors and styles for all buttons and panels |

**Add a heist:** FileSystem → right-click `data/heists` → New Resource → HeistData. Fill in the fields, then in `Game.tscn` select a location and add the heist to its **Heists** list.

**Add a location:** in `Game.tscn`, duplicate `Map/Locations/Market`, move it, and change Id, Display Name, Description and Icon in the Inspector.

---

## Roadmap

| Version | Weeks | Focus |
|---|---|---|
| ✅ v0.1 | Sep 2026 | First main menu |
| ✅ v0.2 | done | Menus, clock, map, 1 heist |
| v0.3 | Nov 2 – Nov 22 | Hunger, sleep, food |
| v0.4 | Nov 23 – Dec 13 | Weekly debt, saving, more easy heists |
| v0.5 | Dec 14 – Jan 24 (incl. Christmas break) | Items, shop, hard heists |
| v0.6 | Jan 25 – Mar 7 | Story, sister, morality, endings |
| v0.7 | Mar 8 – Apr 4 | Your art, sound, playtests, balance |
| Final | Apr 5 – May | Feature freeze, report, presentation |

### v0.3: Hunger, sleep and food (P1.2)
- [ ] Track `hunger_hours` and `sleep_debt` in GameState. Hunger goes up by 1 per in-game hour
- [ ] Hunger levels: 0–4 h full, 4–7 okay, 7–10 hungry I, 10–14 hungry II, 14+ hungry III
- [ ] **Sleep debt:** each sleep adds (8 − hours slept), and every hour over 8 removes one hour of debt (minimum 0)
  - Levels: 0 rested, under 2 okay, 2–4 tired I, 4–6 tired II, 6+ tired III
- [ ] Home: **Sleep** action (choose how many hours) and **Cook** action
- [ ] Food:
  - Grocery shop: cheap, but you cook at home (30–120 min)
  - Food stand: more expensive, fast
  - Meal sizes: small (−4 h hunger), normal (−8 h), big (back to full)
- [ ] Effects: each hunger or tiredness level makes the green zone smaller and the needle faster. Being tired also makes actions take longer
- [ ] HUD: hunger and tiredness indicators
- [ ] Shops have opening hours

### v0.4: Weekly debt, saving, more easy heists (P1.2, P1.3)
- [ ] Weekly quota to the criminal organization that grows every week. The game lasts 4 weeks
- [ ] HUD: "Debt due in X days: N din"
- [ ] Payday scene, plus the missed-payment rule *(open question below)*
- [ ] Game over screen and end-of-month screen
- [ ] Save/load: autosave every morning, plus a **Continue** button in the main menu
- [ ] 2 more easy heists (for example a kiosk and the bus station). They reuse the timing bar with different numbers, so each is just a new `.tres` file
- [ ] First balance pass: can you pay week 1–2 with easy heists alone?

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
- All text in English first
- Easy heists: the same timing bar, harder each time, and your score decides the loot

## Open questions (decide before the version that needs them)
- **v0.3:** What happens if you never sleep? *(Suggestion: every hour awake past 16 h adds 1 h of sleep debt.)*
- **v0.4:** If you miss a payment, is it game over, one warning, or rolled over with interest? How big are the quotas? Should wariness at a place cool down over a few days?
- **v0.4:** Saving: autosave every morning *(suggested)* or manual save slots?
- **v0.5:** Are items kept or used up? Can you get caught by the police when a heist fails?
- **v0.6:** Is morality visible or hidden? How many endings? What does time with your sister give you besides trust?
- **General:**
  - The planning doc mentions "classes". Do you mean character classes, skills, or nothing?
  - Where are the non-Kenney assets from? You need this for the credits in the report.
  - Forward+ or Compatibility renderer? Compatibility is lighter on a school computer.

## Housekeeping
- **Godot editor:** if files change outside the editor (for example when Claude edits them), use **Project → Reload Current Project** before saving anything. Otherwise the editor can overwrite the new files with its old copies.
- **GitHub:** this folder is a clone of `sevakomxxx/On-the-clock`, and the game lives in its `on-the-clock/` subfolder. Run `git pull` before you start working and `git push` when you're done, so home and school stay in sync.
- **Asset pack:** only the assets the game uses are in the repo. The full pack is `Assets.zip` in your Downloads folder.
