# StreamX TV 0.9.19: what still isn't smooth (T2, 31 Dec 2026)

Job T2 from `claude/duet-tv-surf.md`. No code was changed.
Code read: `StreamX-0.9.81-TV-0.9.19.zip` (= `main` 88fd4e8), compared line by line with `StreamX-0.9.81-TV-0.9.17.zip`.
All file:line below are in `app/src/main/java/com/example/streamnest/` of the 0.9.19 zip.

## How it was measured, and what that can and can't show

- Logs: one Fire TV Stick 3rd gen (Android 9, 0.9 GB), TV 0.9.19 only, two short sessions:
  30 Dec 02:50–03:00 and 31 Dec 02:42–03:01 (log clock). 4 starts, 13 Home visits, 11 player visits.
  Files: `logs/2026-12-30/tv/<account>/device.txt` from line 3127 (first 0.9.19 start) and `logs/2026-12-31/tv/<account>/device.txt`.
- Frame lines come from `FrameStats` (MemWatch.kt:102-152): a frame is **late** when its work is over 1.5 frames (25 ms at 60 Hz).
  One line per screen visit, only when 30+ frames were drawn. So a line says *which page*, never *which moment*.
  Title page visits (under 30 frames) and the side menu / Search inside Home have no line of their own.
- Times between pages come from the log's own times: the remote key (logged when released) to the next `SCREEN` line
  (written once the new page is composed). Good to ±50 ms, not frame-exact.
- **Measured** = a number from these logs. **Guess** = read from the code only, not proven on the Stick.
  Nothing here was felt on a real Stick by me, and no emulator was used (an emulator can't show smoothness anyway).

### The numbers in short (measured)

| Page | Visits | Late frames | Average frame | Worst frame |
|---|---|---|---|---|
| Who's watching (start) | 4 | 15–36 % | 22–45 ms | 0.7–2.1 s |
| Home | 13 | 0.5–30 % | 10–21 ms | 31 ms – 1.6 s (most 0.8–1.6 s) |
| Player (loading + film) | 11 | 32–95 % | 26–42 ms | 0.27–0.62 s |

| Move | Times (ms) |
|---|---|
| Back from a title page to Home | 805, 825, 850, 864, 877, 884, 920, 1055, 1137 (9 of 9 over 0.8 s) |
| Home to a title page (OK) | 58–222 |
| Title page to player (OK on Play) | 184, 244, 246, 296, 343, 381, 438, 790, 872, 906 |
| Profile picked to Home | 800, 1900 (key) · 403, 519, 1268, 1450 ("time to Home" line to Home line) |

Better than 0.9.18 (measured): Home in the 0.9.18 sessions of 30 Dec was 36–76 % late; in 0.9.19 it is 0.5–30 %.
Not the same actions, so this is a rough comparison.

Memory is fine in these logs (measured): app 13–105 MB of 256, native 11–69 MB, box free never under 210 MB,
no "memory high" line at all. Memory is not what makes it stutter now.

## The 10 biggest, biggest first

| # | Place | What is felt | Cause in the code | Proof | Fix | Risk |
|---|---|---|---|---|---|---|
| 1 | **Player loading screen** (every play, 6–15 s; the whole time when no link works) | Red border line and heartbeat move in jerks; the remote reacts late while a film opens | While the screen animates, the plugins fire 140–570 requests (search, link pages, file hosts) at normal thread priority: `Dispatchers.IO` in PluginSources.kt:504, 524, 708 and CsPlugins.kt; only file sites wait (3 at a time, PluginSources.kt:243 and 679), OTT plugins never wait. The screen redraws all the time: two animated vectors (TvLoading.kt:160 border, 183 heartbeat) on top of a card with a big 26 dp shadow (TvLoading.kt:151) | **Measured**: Loki S1E1, no picture for 59 s: 981 frames, **94.8 % late**, avg 38 ms (about 16 frames a second) while 570 requests ran. Visits that were mostly loading: 74–79 % late. Which of the three costs most: **guess** | Weak boxes: run plugin and link work on its own small pool (2–3 threads) at background priority (`THREAD_PRIORITY_BACKGROUND`); cap OTT plugins too; drop the 26 dp shadow (plain border); keep one animated thing on this screen, not two | Medium: finding a source may take a little longer. Compare "first picture" times before and after |
| 2 | **Back from a title page to Home** | About one second frozen on every Back; the posters come back one by one | TvApp.kt:258 `when (val top = stack.lastOrNull())` shows only the top page. Home (the `null ->` branch, TvApp.kt:284) is thrown away when a title page opens and built again from nothing on Back: hero deck, every visible row, every picture | **Measured**: 805–1137 ms, 9 of 9 times; the other way takes 58–222 ms. The Home visits that start with a Back have a worst frame of 816–871 ms | Keep Home alive under the title page (drawn only when on top, no focus while hidden), free it only when the player starts. At least keep its rows' state and pictures | Medium–high: Home stays in memory while a title page is open; a hidden Home must never take focus |
| 3 | **Who's watching → Home** (each start) | The profile pick freezes for 0.4–1.9 s, then Home fades in | The first Home is built in one frame: first rows built on the main thread on purpose (TvHome.kt:187, first `tvBuildShelves`), all rows and the hero composed at once, and the whole page fades and scales (TvApp.kt:241-245) | **Measured**: key → Home 800 and 1900 ms; "time to Home" → Home line 403–1450 ms; Who's watching worst frame 690–2070 ms. What inside costs most: **guess** | First frame: hero + first two rows only, the rest one frame later; fade only (no scale) on weak boxes | Low–medium: lower rows appear a moment later |
| 4 | **Home in the first 20–40 s after start, and after a film** | Moving stutters; rows change while you are on them | Fresh catalogs replace the cached rows (AppViewModel.kt:1004) and the cinema check (TvHome.kt:164-178, 40+ TMDB lookups in the logs) rebuilds them again; each new list re-lays out the rows under your focus. After a film starts, **all** Home pictures are dropped from memory (PlayerScreen.kt:1892-1900, "30 MB of Home pictures let go"), so back on Home every poster is decoded from disk again, 2 at a time (MainActivity.kt:57) | **Measured**: first Home after a start 7.1 %, 13.8 %, 20.8 % late (45–81 requests in the visit); Home after a film 29.8 %; quiet Home visits (0–7 requests) 0.5–3.3 %. That the row changes cause it: **guess** (good fit) | Don't publish new rows while a key was pressed in the last ~2 s; apply them when the remote rests, keeping the focused card. When a film starts, keep the first 3 rows' posters (trim the cache to half instead of clearing it) when the box has 200+ MB free | Low: rows update a little later; a few MB more during the film |
| 5 | **Moving ◀ ▶ along a row** (the move used most) | The card opening "pushes" the row; holding ▶ is uneven | TvExpandCard (TvHome.kt:957-979) grows 120 → 360 dp with `tween(200)`. 0.9.18 moved the read into layout, but it is still **a new layout of the whole row every frame**; the old card shrinks at the same time and the row scrolls to keep it in view (TvCommon.kt:309, platform BringIntoView): three moves at once (rule: two). Holding ▶ repeats every 125 ms (MainActivity.kt:172), so each 200 ms tween restarts from zero speed. Continue row: TvContinueCard width 420 → 600 dp read in composition (TvHome.kt:845), so it recomposes every frame (plan B2.10 not done there) | **Guess** from the code. Single presses look fine in the logs (a quiet Home with 13 ▶ presses: 1.3 % late); holding is not measured | Keep each card's layout size fixed; open it in the draw step (scale / reveal in `graphicsLayer`, neighbours moved with translation), with a retargetable spring like `surfSpring`; row scroll by a fixed step | Medium: the look changes a little (this is also T4's card job) |
| 6 | **Player, first 1–2 minutes of a film** | Controls, panels and the seek bar feel slow right after the picture starts | This title's own searches keep running after the picture is up (PlayerScreen.kt:740 keeps the playing key; file-site link pages for Upgrade quality). In Harry Potter 2: 200+ requests to file hosts in the first ~60 s, then quiet. Same normal priority as #1 | **Measured**: visits with a picture: 32–41 % late, with 70–341 requests per visit. The moment inside the visit is not logged: **guess** that it is the first minute | Weak boxes: Upgrade searches wait until 60 s of steady play and pause while the controls or a panel are open; the low-priority pool from #1 | Low–medium: a better copy is found later |
| 7 | **▼ ▲ between Home rows** | Holding ▼ goes row by row with a jolt each time; a new row shows grey cards first | `scrollToSection` (TvHome.kt:292-303) cancels the running scroll and starts a new `animateScrollToItem` on every row change, so the speed drops to zero at each press; each row that comes into view composes a LazyRow with 6–9 cards and starts their picture loads during the scroll | **Guess** (no per-moment frame line) | One retargetable animation for the list (keep speed when the target moves); compose the next row before it is needed (prefetch one row ahead) | Low |
| 8 | **Title page → player** | Play waits 0.2–0.9 s before anything moves | The title page is thrown away (TvApp.kt:258) and the whole player screen (PlayerScreen.kt, 9 000 lines) is composed, and the player built, in the same frame | **Measured**: 184–906 ms (10 plays). Where the time goes: **guess** | Show the loading screen first, build the player and the rest one frame later | Low–medium |
| 9 | **Changing quality / Upgrade** | A short hitch when it switches; the switch often fails | 0.9.19 took back plan B2.1 (PlayerScreen.kt:3881): weak boxes open a second full player again for each switch | **Measured**: "players 1" during switches, app memory +13 MB (30 → 43 MB); two of three switches ended at once with IO_BAD_HTTP_STATUS. The hitch itself: **guess** | Keep the quiet second player, but give it a smaller buffer on weak boxes and check the link (a small range request) before building it | Medium |
| 10 | **Side menu open / close** | The menu opens a bit heavily | TvSidebar.kt:99 reads the animated value `p` in composition, so the whole menu recomposes every frame for 200 ms; with the floating / orbit style the capsule width changes (layout, TvSidebar.kt:141); a full-screen gradient fades (TvSidebar.kt:124) | **Guess** (the menu has no frame line of its own) | Read `p` only in `graphicsLayer`; capsule with scaleX instead of width; spring instead of tween | Low |

## Plan check: `claude/streamx-tv-smooth-plan.md` in the real 0.9.19 code

Commit words were not trusted; each point was looked up in the code.

| Point | State | Where |
|---|---|---|
| B1.1 focus guard | **Half done** | TvCommon.kt:175-205 (`tvFocusRequester` + `orFocusDefault`), TvHome.kt:373-377, TvStart.kt:297, 315, 354, 385-386 done. Title page: `tdFocus` puts plain `focusRequester` on (TvDetail.kt:141), so `orFocusDefault` at TvDetail.kt:470 and 660 can't see a gone card: no guard there (crash risk, not smoothness) |
| B1.2 second player leak | Done | PlayerScreen.kt:3881-3891 (one swap at a time), `finally` at the end of `ottSwapTo`, `trySwap` rethrows cancel, onDispose releases `shadow` |
| B1.3 warm-up searches | Done | TvApp.kt:126-136: none on weak boxes; others every 15 min, in front, no film |
| B1.4 hidden WebView | Done | TvDetail.kt:270 (skipped on weak boxes) |
| B1.5 catalogs decoded off main | Done | AppViewModel.kt:974-976 |
| B1.6 arrow keys log | Done | ActLog.kt:184-188 |
| B1.7 hero slides while using rows | Done | TvHome.kt:536-538 (`TvIdle.lastKeyAt` + app in front) |
| B1.8 dead effect | Done | PlayerScreen.kt:5003-5006 (phone only now) |
| B1.9 frame and memory lines | Done | MemWatch.kt:123, PlayerScreen.kt:1902-1914. One line per page only (see "Before T3") |
| B1.10 preload size mode | Done | TvCommon.kt:224-229, `fill = true` in TvHome.kt and TvLoading.kt |
| B2.1 no second player on weak boxes | **Taken back in 0.9.19** | PlayerScreen.kt:3881 (it broke Upgrade quality). See #9 |
| B2.2 VLC and language lock | Done | PlayerScreen.kt:1210-1212, 1229, 1707-1735, 3625-3646 |
| B2.3 old searches stop | Done | PluginSources.kt:541, TvDetail.kt:267, PlayerScreen.kt:740 |
| B2.4 AI picks cached, 2 at a time | Done | Ai.kt:260-266, 291-304 |
| B2.5 rows built off main | Done, except the first build (on purpose) | TvHome.kt:179-195. See #3 |
| B2.6 wide pictures near focus only | Done | TvHome.kt:402, 965-970 |
| B2.7 12 downloads, 2 decodes | Done | MainActivity.kt:57, 293 |
| B2.8 TV memory watch | Done | MemWatch.kt:42-77, MainActivity.kt:192; Home pictures freed at film start (PlayerScreen.kt:1892) costs at return, see #4 |
| B2.9 player recomposes twice a second | **Half done** | `tvRead` for intro, recap, credits, next episode (PlayerScreen.kt:3741, 4871, 4949, 4971, 5590-5640). `pos` (updated every 500 ms, PlayerScreen.kt:2881) is still read in composition by the time texts, seek bars and Next pill (PlayerScreen.kt:5661, 5756, 5881-5889, 6015-6053). Probably small scopes; not checked on the Stick |
| B2.10 card width read in layout | **Half done** | TvExpandCard: TvHome.kt:972-978 (still a layout every frame). TvContinueCard: TvHome.kt:845 unchanged |
| B2.11 subtitle cap on TV | Done | PlayerScreen.kt:414 (log: "subtitles 4 (327 left out)") |
| B3 Home button pauses and frees | Done | PlayerScreen.kt:5021-5050 |
| B3 hold-to-scroll pacing | Done | MainActivity.kt:166-175 |
| B3 seek previews only on the bar | Done | PlayerScreen.kt:919-921, 7096 |
| B3 30 s jumps to keyframes | Done | PlayerScreen.kt:4528-4532 |
| B3 saves off main, lighter sync | Done | AppViewModel.kt:518-561; Cloud.kt:447-453, 472-477, 604 |
| B3 safer decoder retry, 4 s back buffer, shrinking buffer | Done | PlayerScreen.kt:284-295, 2135-2154 |
| B3 recorded baseline profile for TV | **Missing** | `app/src/main/baseline-prof.txt` is 6 wildcard lines (whole app + Compose), not recorded, nothing TV-only |
| B3 R8 optimise, newer Compose | **Missing** (planned last) | The TV app ships `assembleTvDebug` (build.yml:46) with `proguard-android.txt` (no optimise), Compose BOM 2024.10.01 |

Count: 22 done, 4 half done, 3 missing (one of them taken back on purpose).

## How Xstream on the phone moves, and what TV does instead

Read only, `SurfUi.kt` in the Xstream repo.

- `surfSpring(response, damping)` (SurfUi.kt:117) is a spring set by feel: how long it takes to arrive (0.28–0.62 s) and how much it bounces
  (0.68–1.0). A spring keeps its speed when the target changes in the middle (`Animatable.animateTo` with velocity, e.g. SurfUi.kt:283, 288, 384, 689).
- Almost everything moves in the draw step only: translation, alpha, scale in `graphicsLayer` (SurfUi.kt:307, 340, 528, 538, 821).
  Sizes don't change on every frame (one exception: a panel's height, SurfUi.kt:624).
- TV today: fixed tweens that restart from zero speed on each key: focus ring and scale `tween(150)` (TvCommon.kt:123),
  card width `tween(200)` as a layout change (TvHome.kt:957), Continue card `tween(220)` in composition (TvHome.kt:845),
  side menu `tween(200)` in composition (TvSidebar.kt:99), a new `animateScrollToItem` per row (TvHome.kt:292-303).
  The hero deck already moves only in the draw step (TvHome.kt:628-640).
- So the two gaps are: (1) springs that keep speed instead of tweens that restart, (2) no layout change while something moves.
  Both fit the Stick (draw-step moves are cheap there). T3 can fix #5, #7 and #10 this way without a new look.

## Before T3: what the logs can't show yet

- The frame line is per page, so a stutter can't be tied to a moment (#5, #7, #10 are guesses for that reason).
  Suggested: a "slow burst" line when 5+ late frames come in a row (page, last key, worst ms; at most one every 10 s),
  and one line per held key run (key, how long, frames, late). Log only, no risk for viewers.
- Title page visits are too short (under 30 frames) to get a line: lower the minimum for TV, or log them together.

## Not checked

- No real Stick in my hands and no emulator run: nothing here is felt, only measured from logs or read in code.
- Only one Stick and one account; two short sessions (about 30 minutes). The log clock's time zone is not known.
- Search, Settings, collection and person pages: no visits with their own frame line in these logs.
- The Glass theme (TvLook.kt:337-360 blurs and fades a full-screen picture on every focus change) was not checked;
  it's only on when the theme is Glass, and I don't know which theme the Stick uses.
- Whether the wildcard baseline profile was ever compiled on the Stick (Android does it while the box is idle).
