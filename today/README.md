# StreamX TV today: screenshots (job T1)

Pictures of every StreamX TV page that could be reached, as the app looks today, for the Surf UI design.

## What was used

- **App:** TV 0.9.19 (versionCode 76), built from `StreamX-0.9.81-TV-0.9.19.zip` (main = 88fd4e8), debug build as published, plus the emulator's x86 libraries (`-PemuX86`).
- **Device:** Android TV emulator, Android 9, 1920 x 1080 at 320 dpi, 1 GB memory and a 256 MB app heap (like the Fire TV Stick 3rd gen). Software graphics (swiftshader), no window.
- **Where:** GitHub Actions, workflow `.github/workflows/tv-shots.yml` on this branch. The keys pressed are in `today/tools/plan.txt` (last round), run by `today/tools/shots.sh`. Raw pictures of each run go to the scratch branch `tv-surf-shots-raw` (force-pushed, can be deleted).
- **Remote:** only arrow keys, OK, Back and Enter (`adb shell input keyevent`), and `input text` for the TV keyboard.

## No real account, made-up data

- Sign-in: **Skip for now**. No account, no key, no email anywhere.
- Profiles: the app's own defaults **Me** and **Kids** (made for a new install).
- The emulator copy has the access gate switched off, **only inside the workflow** (`accessGate` / `accessDevices` taken out of `Feature.STABLE` before the build). Without that, an account-less install stops at "Sign in to continue". The zip and `main` are not changed.
- Collection: a made-up collection **Weekend Picks** (`today/tools/collection.json`, three folders that show public catalog rows) was copied onto the emulator, because collections only come from an import or an account.
- Films and series on Home are the public catalogs the app shows to everyone (Cinemeta, TMDB pictures). Nothing was watched or saved before, so there's no "Pick up where you left off" row.
- The QR code on the sign-in page is blurred in `02` (it was a live pairing code).

## Smoothness

None of this says anything about smoothness. The emulator draws with software graphics on a shared server, so it can only show the look. Smoothness counts only from logs of a real Stick (that's job T2).

## The pictures

| File | What it shows | Drawn by |
|---|---|---|
| `01-opening-splash.png` | Opening: logo splash | `TvStart.kt` `TvStartupSplash` |
| `01b-opening-first-frame.png` | First frame after launch (empty dark screen before the splash) | `TvApp.kt` |
| `02-sign-in-with-phone.png` | First start: sign in with your phone (QR blurred), Sign in with email, Skip for now | `TvLink.kt` `TvLinkGate` |
| `03-whos-watching.png` | Who's watching, "Opening Me in 4 s" countdown | `TvStart.kt` `TvProfileGate` |
| `03b-whos-watching-kids-selected.png` | Who's watching, Kids selected, countdown stopped | `TvStart.kt` `TvProfileGate` |
| `04-quick-guide.png` | First-run tips card over Home | `Elite.kt` `QuickGuide` (TV tips) |
| `05-first-run-look-picker.png` | First-run look picker (home style, side bar, colours) | `TvLook.kt` `TvLookFirstRun` / `TvLookPane` |
| `06-home-top-side-menu-closed.png` | Home top: hero deck, slim side menu closed | `TvHome.kt` `TvHomeScreen` / `TvHeroDeck`, `TvSidebar.kt` `TvRail` |
| `06b-home-hero-next-card.png` | Hero deck after ▶ (next big card) | `TvHome.kt` `TvHeroDeck` |
| `06c-home-hero-play-button.png` | Hero with Play selected | `TvHome.kt` `TvHeroDeck` |
| `07-home-card-selected.png` | First row (numbered Popular Movies), first card selected | `TvHome.kt` `TvExpandCard`, `TvCommon.kt` |
| `07b-home-card-selected-4th.png` | Same row, 4th card selected | `TvHome.kt` |
| `08-home-further-down.png` | Further down: Popular Series (numbered) | `TvHome.kt` |
| `08b-home-further-down-2.png` | Featured Movies, a card expanded | `TvHome.kt` `TvExpandCard` |
| `08c-home-further-down-3.png` | Featured Series, a card expanded | `TvHome.kt` `TvExpandCard` |
| `09-home-end-of-row.png` | End of a row (30 × ▶) | `TvHome.kt` |
| `10-side-menu-open.png` | Side menu open (Back on Home) | `TvSidebar.kt` `TvRail` |
| `11-home-collection-row.png` | Home row of the made-up collection's folder tiles | `TvHome.kt` `TvFolderTile` |
| `12-search.png` | Search, nothing typed | `TvSearch.kt` `TvSearchScreen` |
| `13-search-keyboard.png` | Search with the TV's own keyboard window | `TvSearch.kt` (`tvTextPrompt`) + Android TV keyboard |
| `13b-search-keyboard-typed.png` | Keyboard window with "dune" typed | same |
| `14-search-no-results.png` | Search finished: "No results" (see below) | `TvSearch.kt` |
| `15-film-page.png` | Film page: hero, Play, trailer, +, more | `TvDetail.kt` `TvDetailScreen` |
| `15b-film-more-like-this.png` | Film page, tab row moved up, More Like This | `TvDetail.kt` |
| `15c-film-more-like-this-card.png` | More Like This, card selected | `TvDetail.kt` |
| `15d-film-cast.png` | Cast tab | `TvDetail.kt` |
| `15e-film-trailers.png` | Trailers & More tab, trailer selected | `TvDetail.kt` |
| `16-series-page.png` | Series page | `TvDetail.kt` `TvDetailScreen` |
| `16b-series-episodes.png` | Episodes tab: seasons and episode list | `TvDetail.kt` (`TdEpisodes`) |
| `16c-series-episode-selected.png` | Episode selected | `TvDetail.kt` |
| `16d-series-more-like-this.png` | Series, More Like This | `TvDetail.kt` |
| `17-player-loading.png` | Player loading: "Trying the fastest servers…" | `PlayerScreen.kt`, `TvExtras.kt` `TvHeartbeat` |
| `17b-player-finding-source.png` | Player loading: "Finding the best source…" | same |
| `17c-player-no-source.png` | Player error: no server has this title | `PlayerScreen.kt` |
| `17d-player-sources-panel.png` | Player's Sources panel (still searching) | `TvExtras.kt` `TvSourcesPanel` |
| `17f-player-buffering.png` | A title playing, buffering spinner | `PlayerScreen.kt` |
| `17g-player-controls.png` | Player controls (OK while playing): title, Quality, Audio & Subtitles, time bar, Watch Next, picture, more | `PlayerScreen.kt` (TV controls, about line 5900) |
| `17h-player-controls-watch-next.png` | Controls, Watch Next selected | same |
| `17i-player-controls-picture.png` | Controls, picture size button selected ("Picture · Original") | same |
| `17j-player-controls-more-button.png` | Controls, the › more button selected | same |
| `17k-player-more-panel.png` | More panel: Sources, Speed, Sleep timer, Sound, Watch together, Next title, Other player, Info | same |
| `17l-player-controls-over-picture.png` | Controls over a playing picture | same |
| `18-collection-page.png` | Collection page (Weekend Picks): tabs and folders | `TvCollection.kt` `TvCollectionScreen` |
| `18b-collection-tile-selected.png` | Collection page, third folder selected | `TvCollection.kt` |
| `19-library-empty.png` | Library, Watchlist empty | `TvSpace.kt` `TvLibraryHub` |
| `19b-library-calendar-empty.png` | Library, Calendar empty | `TvSpace.kt` `TvLibraryHub` |
| `20-my-space.png` | My Space: profile, stats, milestones (all empty) | `TvSpace.kt` `TvMySpaceScreen` |
| `20b-my-space-card-selected.png` | My Space, a card selected | `TvSpace.kt` |
| `21-settings.png` | Settings list, nothing opened | `TvSettings.kt` `TvSettingsScreen` |
| `21a-settings-account.png` | Account & Cloud Sync (not signed in) | `Settings.kt` `AccountScreen` via `SettingsHub.kt` `SettingsHost` |
| `21b-settings-layout.png` | Layout | `SettingsHub.kt` `LayoutPage` |
| `21c-settings-sources.png` | Sources & Extensions | `SettingsHub.kt` `ContentPage` |
| `21d-settings-playback.png` | Playback | `SettingsHub.kt` `PlaybackPage` |
| `21e-settings-network.png` | Network & DNS | `SettingsHub.kt` `NetworkPage` |
| `21f-settings-integrations.png` | Integrations (top) | `Integrations.kt` `IntegrationsPage` |
| `21f2-settings-integrations-down.png` | Integrations, further down | same |
| `21f3-settings-integrations-furthest.png` | Integrations, as far as the remote got (see below) | same |
| `21g-settings-notifications.png` | Notifications | `SettingsHub.kt` `NotificationsPage` |
| `21h-settings-licenses.png` | Licenses & Attribution | `SettingsHub.kt` `LicensesPage` |
| `21i-settings-update-log.png` | Update Log | `SettingsHub.kt` `UpdateLogPage` |
| `21j-settings-advanced.png` | Advanced (top) | `SettingsHub.kt` `AdvancedPage` |
| `21j2-settings-advanced-down.png` | Advanced, further down | same |
| `23-exit-question.png` | Exit question (Back on the open side menu) | `TvExtras.kt` `TvExitDialog` |
| `30-recording-down3-right6-film-back.mp4` | Recording: Home, ▼ three rows, ▶ six cards, open a film, Back | — |

Empty pages: `19`, `19b`, `20`, `14`. Loading pages: `01b`, `17`, `17b`, `17d`, `17f`.

Playback: the player found a source for some films from the CI server, so the controls could be shown. Pictures that showed only a film frame and no app UI were left out.

## What could not be reached, and why

- **Search with results:** the TV search asks TMDB with the key from Settings › Integrations. With no account and no key it says "No results" for every word. No key was added (rule: no keys).
- **Pick up where you left off, a filled Library / My Space:** nothing was watched or saved on this fresh install.
- **A separate AI page:** the TV app has none. The AI assistant is a section near the bottom of Settings › Integrations (`Integrations.kt` line 131). With the remote, focus stopped at the TorBox "Get a free key" button: 40 more ▼ presses didn't move further, so the AI section was never on screen. This may be a focus dead end worth a look.
- **Sign in with email, Add profile, Edit profile, Join a party, Look settings in depth, every sub-page of each Settings section:** not opened, to keep to the list.
- **Player panels inside More** (Sources list with links, Speed, Sound, Info …), Quality and Audio & Subtitles pop-ups: not opened.
