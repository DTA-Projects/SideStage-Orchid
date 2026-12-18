# Orchid Suite

> **Project moved.** Visit [DTA-Projects/Orchid-Suite](https://github.com/DTA-Projects/Orchid-Suite) for current downloads, themes and updates. This repository preserves the previous release.

Orchid Suite is a Windows 11 dashboard for Rainmeter 5. Choose a home layout for media and chat or a work layout for three windows and a horizontal strip of tools. All three editions support the same settings and color themes. The original SideStage folder names keep existing Rainmeter paths working.

## Download and install

Choose one ZIP for your landscape display. Each archive contains one ready-to-copy skin folder.

| Download | Folder inside the ZIP | Setup skin |
|---|---|---|
| [1080p (1920 x 1080)](https://github.com/DTA-Projects/SideStage-Orchid/raw/refs/heads/main/downloads/SideStageOrchid.zip) | [SideStageOrchid](SideStageOrchid) | `Layout1120\Setup.ini` |
| [4K (3840 x 2160)](https://github.com/DTA-Projects/SideStage-Orchid/raw/refs/heads/main/downloads/SideStageOrchid4k.zip) | [SideStageOrchid4k](SideStageOrchid4k) | `Layout2240\Setup.ini` |
| [Work (4K at 150%)](https://github.com/DTA-Projects/SideStage-Orchid/raw/refs/heads/main/downloads/SideStageOrchidWork.zip) | [SideStageOrchidWork](SideStageOrchidWork) | `Setup\Setup.ini` |

1. Install [Rainmeter 5](https://www.rainmeter.net/). [PowerToys](https://github.com/microsoft/PowerToys) is optional for window snapping.
2. Open the downloaded ZIP in File Explorer. Drag the folder inside directly into `Documents\Rainmeter\Skins` or your custom Skins folder. If upgrading, back up your settings and move the previous copy out of Skins first.
3. In Rainmeter, choose **Refresh all**. Expand the folder you copied and load the setup skin listed above. Follow the steps for your resolution below. Unload the other version before switching.

If the same folder name appears twice in the path, move the inner folder directly into Skins. For example, the 4K setup file should be at `Skins\SideStageOrchid4k\Layout2240\Setup.ini`.

## Settings and themes

Open setup and click **Edit settings**, or right-click any widget and choose **Edit Orchid Suite settings**. Save your changes in Notepad, then choose **Refresh all** in Rainmeter. The active file is `@Resources\Settings.inc` inside the installed edition by default.

| Theme setting | Rainmeter colors |
|---|---|
| `Theme=Orchid` | Deep plum, pink and peach (default) |
| `Theme=Glacier` | Midnight blue, cyan and ice blue |
| `Theme=Ember` | Dark brown, copper and amber |

Change the existing `Theme` line to switch palettes. The Firefox theme and the two local browser tools keep their own colors. To build a custom palette, copy an existing file under `@Resources\Themes`, rename it, edit the RGB values and set `Theme` to its name without `.inc`.

| Setting | What to enter |
|---|---|
| `City`, `Latitude`, `Longitude` | Enter a city label and decimal coordinates, then set `WeatherOff=0` to enable Fahrenheit weather. Weather starts off. When enabled, Open-Meteo receives those coordinates every 15 minutes. |
| `DriveLetter` | A volume such as `C:` for storage and system readings |
| `NFLTeams`, `CollegeTeams` | [ESPN codes](#choose-your-football-teams) separated by spaces. Both lists start empty. |
| `HomeLabel1` through `HomeLabel6`, `HomeLink1` through `HomeLink6` | Home shortcut labels and destinations. Slot 4 uses Windows Explorer to open the ChatGPT app by default. |
| `Label1` through `Label6`, `Link1` through `Link6` | Work shortcut labels and destinations |
| `FocusMinutes` | Initial focus duration in whole minutes, 1 through 999 |
| `MixerApp1`, `MixerApp2`, `MixerApp3` | Three distinct audio process names, such as `spotify`, `discord` and `firefox`. Omit paths. Use letters, digits, dots, underscores or hyphens. Master and Game are reserved. |
| `GameApps`, `AutoDetectGames` | Comma-separated process names. Set automatic detection to `0` for listed games only or `1` to also detect full-screen games. |

Use trusted shortcut destinations only. Keep personal settings outside the public repository. The same settings format works in all editions. Only the widgets you load use their corresponding options.

### Share a file across installations on one PC

Each download works on its own. To share settings, copy one complete `Settings.inc` to `Skins\OrchidSuite.inc`. In each participating edition's `@Resources\Source.inc`, change the existing line to `SuiteSettings=#SKINSPATH#OrchidSuite.inc`. Refresh all. **Edit settings** now opens the shared file. To return to independent settings, restore `SuiteSettings=#@#Settings.inc`. Keep the same custom theme files in each participating edition.

### Upgrade from earlier versions

Back up your installed folder. Install the new folder and transfer your choices into the new settings template. Preserve the include line at the bottom. Copy any old football codes, weather coordinates and shortcut values. Convert lines from `Mixer\Games.txt` to a comma-separated `GameApps` value. If you used `ListedOnly.txt`, set `AutoDetectGames=0`. The new mixer reads these settings directly. For existing Work installs, transfer the values from your old settings file into the new template. Reapply the shared path in `Source.inc` after replacing an edition.

## Work setup

Use a landscape 3840 x 2160 display at 150% Windows scaling with no taskbar on that display. The four panels use 2560 x 240 logical pixels across the bottom. Keep Rainmeter at 100% skin zoom and allow per-skin zoom. Work uses built-in Rainmeter measures and Lua. It needs no Afterburner, PowerShell worker or third-party plugin.

1. Load **SideStageOrchidWork > Setup > Setup.ini**. Drag setup fully onto the intended display. Wait for the display number to update.
2. Click **Load panels** once, then **Align here**. Close setup. To reposition later, reopen setup and use **Align here** without reloading the panels.
3. In FancyZones, create three side-by-side Canvas zones above the dashboard. Use the coordinate set matching the editor's canvas size. Shift-drag the apps into place.

| Zone | Logical X, Y | Logical W x H | Physical X, Y | Physical W x H |
|---|---|---|---|---|
| OpenCode | 0, 0 | 720 x 1200 | 0, 0 | 1080 x 1800 |
| Firefox | 720, 0 | 1120 x 1200 | 1080, 0 | 1680 x 1800 |
| Teams | 1840, 0 | 720 x 1200 | 2760, 0 | 1080 x 1800 |
| Dashboard (leave clear) | 0, 1200 | 2560 x 240 | 0, 1800 | 3840 x 360 |

For manual placement, the panels start at logical Y 1200 with X positions 0 (Clock), 520 (Time), 1280 (Desk) and 2040 (System). These are relative to the target display. Each panel can also be loaded independently.

### Work controls

- **Clock** shows local time and date. Weather starts disabled. Use **Edit settings** to set a city, latitude and longitude, then change `WeatherOff=1` to `WeatherOff=0` and refresh. This sends the configured coordinates to Open-Meteo every 15 minutes for Fahrenheit conditions and daily highs and lows.
- **Time** shows UTC, Unix seconds and four US clocks using modern US daylight saving rules. Click the Unix value to copy. **Convert timestamp** opens a local page in your default browser. It accepts Unix seconds, 13-digit milliseconds, ISO timestamps with seconds and US dates with time. Unzoned values use UTC. The page shows UTC, local, epoch seconds and milliseconds.
- **Desk** switches between a Monday-first week, quick links, a scratchpad launcher and six KQL expressions. Click a range to copy it. Use the Work shortcut settings to edit both destinations and labels.
- **Scratchpad** opens a local browser page for non-sensitive reminders. Keep its tab open. The page has no save or sync feature, but browser session recovery may retain contents. Keep case data in approved systems. Neither local page reads your clipboard or sends input to a service.
- **System** shows CPU, memory, disk space used, network throughput, uptime and the busiest reported GPU engine. An unavailable GPU counter may show zero. Change `DriveLetter` in settings to monitor another volume.

Back up local settings outside the repository before upgrading. To remove Work, unload its panels and delete the installed `SideStageOrchidWork` folder.

## Entertainment setup

The mixer and hardware panels launch local Windows PowerShell helpers. The mixer compiles the included C# source locally. Review the files for your version before loading.

| Version | Mixer | Audio source | Sensors |
|---|---|---|---|
| 1080p | [Mixer.ps1](SideStageOrchid/Mixer/Mixer.ps1) | [OrchidCore.cs](SideStageOrchid/Mixer/OrchidCore.cs) | [Sensors.ps1](SideStageOrchid/Hardware/Sensors.ps1) |
| 4K | [Mixer.ps1](SideStageOrchid4k/Mixer/Mixer.ps1) | [OrchidCore.cs](SideStageOrchid4k/Mixer/OrchidCore.cs) | [Sensors.ps1](SideStageOrchid4k/Hardware/Sensors.ps1) |

### 1080p setup

At 100% Windows scaling, load **SideStageOrchid → Layout1120 → Setup.ini** and click **Load all widgets with Network** once. If the target display begins at desktop coordinates (1920, 0), click **Align right display**. Otherwise drag the panels into place using the table below. Close setup.

### 4K setup

1. Load **SideStageOrchid4k → Layout2240 → Setup.ini**. Drag the setup panel fully onto the intended 4K monitor. Wait for its display number to update.
2. Click **Load all widgets with Network** once. To use a subset, load only those skins in Manage instead. For local time, UTC and Unix time, choose **Football → LogClocks2240.ini**.
3. Click **Align loaded widgets on this display**, then **Close setup**. Alignment uses the monitor containing setup, so it can be left, right, above or below the primary display. Run alignment again after changing the display arrangement or scaling.

The 4K skins use double the original dimensions. Alignment uses Rainmeter 5 [display variables](https://docs.rainmeter.net/manual/variables/built-in-variables/) and [per-skin zoom](https://docs.rainmeter.net/manual/bangs/#SetZoomFactor) to compensate for Windows scaling. Allow individual skin zoom. At fractional scaling, rounding can leave small seams. Use 100% scaling and 100% skin zoom as the reference layout. If alignment is unavailable, position the panels manually using the table.

## Window layout

Both layouts use the full display with no taskbar on it. All values are physical pixels from the top left of that monitor. Create **only the first two rows** as zones in the FancyZones Canvas editor. If the editor uses scaled coordinates, divide physical values by the Windows scaling factor.

| Window or widget | 1080p X, Y | 1080p W × H | 4K X, Y | 4K W × H |
|---|---|---|---|---|
| Firefox (YouTube) / Spotify | 0, 0 | 1120 × 760 | 0, 0 | 2240 × 1520 |
| Discord / ChatGPT | 1120, 0 | 800 × 900 | 2240, 0 | 1600 × 1800 |
| Switchable strip | 0, 760 | 1120 × 50 | 0, 1520 | 2240 × 100 |
| Hardware | 0, 810 | 1120 × 50 | 0, 1620 | 2240 × 100 |
| Music | 0, 860 | 624 × 220 | 0, 1720 | 1248 × 440 |
| Mixer | 624, 860 | 496 × 220 | 1248, 1720 | 992 × 440 |
| Clock and weather | 1120, 900 | 800 × 180 | 2240, 1800 | 1600 × 360 |

### Restore and switch windows with FancyZones

1. Open **PowerToys → FancyZones**. Apply the two-zone Canvas layout above to your second display.
2. Under **Window behavior**, enable **Move newly created windows to the last known zone** and turn off **Move newly created windows to the current active monitor** for this setup.
3. Hold **Shift** and drag each window by its title bar until its zone highlights. Drop Firefox and Spotify into the left zone, then Discord and ChatGPT into the right zone.
4. Focus a window and press **Win + Page Up** or **Win + Page Down** to cycle through windows snapped to that zone. Fully quit and reopen the apps to test automatic placement.

For on-demand use, start PowerToys at sign-in and open the four apps as needed. If switching fails even though the windows look aligned, Shift-drag both windows into the same zone again. [PowerToys Workspaces](https://learn.microsoft.com/en-us/windows/powertoys/workspaces) can restore window positions without snapping them, and [FancyZones switching](https://learn.microsoft.com/en-us/windows/powertoys/fancyzones) requires snapped windows.

### Fix Discord opening past the right edge

The example below is for 1080p only. If Discord already fits, skip this step. On the tested setup, Discord saved a width of 940 pixels for the 800-pixel zone. The following workaround restored the window controls and keyboard switching.

1. Quit Discord from the system tray. Press **Win + R**, enter `%AppData%\discord`, and back up `settings.json`.
2. Edit the existing file. Merge the keys below into the top-level object, updating existing keys in place. Keep unrelated settings and check the commas between entries.

```json
{
  "MIN_WIDTH": 800,
  "MIN_HEIGHT": 500,
  "IS_MAXIMIZED": false,
  "IS_MINIMIZED": false,
  "WINDOW_BOUNDS": {
    "x": 3040,
    "y": 0,
    "width": 800,
    "height": 900
  }
}
```

Discord uses desktop coordinates. This example assumes the second display starts at (1920, 0), so the right zone starts at **1920 + 1120 = 3040**. For another arrangement, add the zone’s local X and Y to the second display’s desktop origin.

Save and reopen Discord using its normal shortcut. Check that the close button is visible and test switching with ChatGPT. Repeat after quitting and reopening Discord.

These settings are unofficial and may be rewritten or ignored after an update. To undo the edit, quit Discord and restore your backup.

## Make it yours

Open [settings and themes](#settings-and-themes) to customize either home edition.

- **Strips** — Use the arrows to cycle through network and uptime, focus timer, stopwatch, week calendar, quick links, log clocks, storage, trends and stereo levels. Select football in setup or under Rainmeter’s Football variants. To switch back, load `Network1120.ini` or `Network2240.ini`.
- **Quick links** - The ChatGPT button launches the Windows ChatGPT desktop app. If your installation uses a different app ID, run `Get-StartApps -Name ChatGPT` in PowerShell and replace the ID after `shell:AppsFolder\` in `HomeLink4`.
- **Football** - [Choose your teams](#choose-your-football-teams) before using the ticker. Both lists start empty.
- **Music** — Spotify and YouTube can both supply the current Windows media session. The 48-band visualizer follows system output. If artwork is missing, check that the app exposes playback controls to Windows.
- **Mixer** — Click a channel label to mute, scroll to adjust, or drag its slider. Discord may show IDLE until it has an audio session. Focus a fullscreen or borderless game while it plays audio for automatic detection. Use `GameApps` in settings for manual matching.
- **Hardware** — Start MSI Afterburner with CPU and GPU usage and temperature monitoring enabled. The reader can also use HWiNFO gadget data. Windows fallback readings can differ from Afterburner and unavailable temperatures show dashes.

### Choose your football teams

The 1080p and 4K tickers ship with no favorites. Add at least one team to see games.

1. Right-click a widget and select **Edit Orchid Suite settings**.
2. Find your team in ESPN's [NFL directory](https://www.espn.com/nfl/teams) or [college football directory](https://www.espn.com/college-football/teams). Open the team page and look for the short code after `/name/` in its address. For example, `/name/dal/` gives `DAL`. You can also check the abbreviation on the [NFL scoreboard](https://www.espn.com/nfl/scoreboard) or [college scoreboard](https://www.espn.com/college-football/scoreboard).
3. Under `[Variables]`, enter the codes after `NFLTeams=` or `CollegeTeams=`. Separate codes with spaces. Leave either line empty to skip that league.

Example with two NFL teams and no college teams

```ini
NFLTeams=DAL MIA
CollegeTeams=
```

4. Save the file, choose **Refresh all** and load the Football strip. Only games on the current ESPN scoreboards appear. Keep a copy of your two settings before replacing the skin during an upgrade.

## Firefox theme

[Open the Orchid theme in Firefox Color](https://color.firefox.com/?theme=XQAAgAAqBAAAAAAAAABBqYhm849SCicxcUd2CT48j3MSvfnUYEJFt2bcq0Iuu-NEtgkT5iCmJjfUpbttBKi0351IeXTT-LI2ZkMjsvS4jKB09LBTFGLocoHNU6sJ-ANhREcTHSfrzFO6-LotEnyGyUBvBVi6q0m_Q0qAm-1s-bDZmDiPp64oZQPg61c9RMh6MTdqi2oYbCJh9Kk77Fhd2bM6yxQVNarMQpgqIoufA29FcHTgIxmBWXMzLNElxpBini1j1FHxdK1IencrIOo7iR7GOdVhotGAIsN6H8QlnvY4GCYp85C14KvvjoHuO6FT4_t4SKvBgCMj9rvvAm0QjO-Lou6Dkc7cwe2iquKQm4WdFbZkxu0U7nEVyBmCOcpHzwHgxkqII54Oa2R9N8yWKBjtHLBfB4IxQlVBO_vfmZcNljwxpluxM-ndDrAB3ntohqg-gfIfzwoH8tcFKtEazEdKEagRweMWnU7ZjwGWFMObohCw_K7Qd2nm3zWM78lVjgyy_zsmcat2dfxgWgbzB9qaugCNy7hQiYDCvT-fV_pR6SymmKJWsTRzGbPG_fz0lls0DNPrrK_jzfngw-ri-3_9h3XA) or open [Preview.html](Firefox/Preview.html) locally to inspect the palette. The theme is optional and does not include wallpaper, bookmarks or a browser profile.

For a temporary test, open `about:debugging#/runtime/this-firefox`, choose **Load Temporary Add-on**, and select [manifest.json](Firefox/manifest.json). The unsigned theme is removed when Firefox restarts.

## Remove

Unload the skins in Rainmeter, then remove the installed `SideStageOrchid` or `SideStageOrchid4k` folder. The Firefox theme and FancyZones layout are managed separately.

## License

Orchid Suite is distributed under the [MIT License](LICENSE). A copy is included in each skin ZIP.
