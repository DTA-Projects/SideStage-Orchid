# SideStage Orchid

A Windows 11 second-monitor dashboard for Rainmeter 5. Keep a video on the left and chat on the right, with music controls, a volume mixer and system stats visible below. The matching Firefox theme uses orchid pink, peach and deep plum.

## Download and install

Choose one ZIP for your landscape display. Each archive contains one ready-to-copy skin folder.

| Download | Folder inside the ZIP | Setup skin |
|---|---|---|
| [1080p (1920 x 1080)](https://github.com/DTA-Projects/SideStage-Orchid/raw/refs/heads/main/downloads/SideStageOrchid.zip) | [SideStageOrchid](SideStageOrchid) | `Layout1120\Setup.ini` |
| [4K (3840 x 2160)](https://github.com/DTA-Projects/SideStage-Orchid/raw/refs/heads/main/downloads/SideStageOrchid4k.zip) | [SideStageOrchid4k](SideStageOrchid4k) | `Layout2240\Setup.ini` |

1. Install [Rainmeter 5](https://www.rainmeter.net/). [PowerToys](https://github.com/microsoft/PowerToys) is optional for window snapping.
2. Open the downloaded ZIP in File Explorer. Drag the folder inside directly into `Documents\Rainmeter\Skins` or your custom Skins folder. If upgrading, back up your settings and move the previous copy out of Skins first.
3. In Rainmeter, choose **Refresh all**. Expand the folder you copied and load the setup skin listed above. Follow the steps for your resolution below. Unload the other version before switching.

If the same folder name appears twice in the path, move the inner folder directly into Skins. For example, the 4K setup file should be at `Skins\SideStageOrchid4k\Layout2240\Setup.ini`.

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

For 4K, edit [ClockWeather1600.ini](SideStageOrchid4k/ClockWeather/ClockWeather1600.ini), [Football2240.ini](SideStageOrchid4k/Football/Football2240.ini) and [Games.txt](SideStageOrchid4k/Mixer/Games.txt) in the 4K folder. The network strip is [Network2240.ini](SideStageOrchid4k/Football/Network2240.ini). The links below point to the 1080p versions.

- **Weather** — [ClockWeather800.ini](SideStageOrchid/ClockWeather/ClockWeather800.ini) uses New York as an example. Change the city label and the latitude and longitude in the forecast URL. Refresh the skin. [Open-Meteo](https://open-meteo.com/) receives those coordinates every 15 minutes.
- **Strips** — Use the arrows to cycle through network and uptime, focus timer, stopwatch, week calendar, quick links, log clocks, storage, trends and stereo levels. Select football in setup or under Rainmeter’s Football variants. To switch back, load Network1120.ini.
- **Football** — Edit NFLTeams and CollegeTeams in [Football1120.ini](SideStageOrchid/Football/Football1120.ini). Separate ESPN abbreviations with spaces. The ticker depends on ESPN scoreboard availability.
- **Music** — Spotify and YouTube can both supply the current Windows media session. The 48-band visualizer follows system output. If artwork is missing, check that the app exposes playback controls to Windows.
- **Mixer** — Click a channel label to mute, scroll to adjust, or drag its slider. Discord may show IDLE until it has an audio session. Focus a fullscreen or borderless game while it plays audio for automatic detection. Add executable names to [Games.txt](SideStageOrchid/Mixer/Games.txt), one per line, for manual matching.
- **Hardware** — Start MSI Afterburner with CPU and GPU usage and temperature monitoring enabled. The reader can also use HWiNFO gadget data. Windows fallback readings can differ from Afterburner and unavailable temperatures show dashes.

## Firefox theme

[Open the Orchid theme in Firefox Color](https://color.firefox.com/?theme=XQAAgAAqBAAAAAAAAABBqYhm849SCicxcUd2CT48j3MSvfnUYEJFt2bcq0Iuu-NEtgkT5iCmJjfUpbttBKi0351IeXTT-LI2ZkMjsvS4jKB09LBTFGLocoHNU6sJ-ANhREcTHSfrzFO6-LotEnyGyUBvBVi6q0m_Q0qAm-1s-bDZmDiPp64oZQPg61c9RMh6MTdqi2oYbCJh9Kk77Fhd2bM6yxQVNarMQpgqIoufA29FcHTgIxmBWXMzLNElxpBini1j1FHxdK1IencrIOo7iR7GOdVhotGAIsN6H8QlnvY4GCYp85C14KvvjoHuO6FT4_t4SKvBgCMj9rvvAm0QjO-Lou6Dkc7cwe2iquKQm4WdFbZkxu0U7nEVyBmCOcpHzwHgxkqII54Oa2R9N8yWKBjtHLBfB4IxQlVBO_vfmZcNljwxpluxM-ndDrAB3ntohqg-gfIfzwoH8tcFKtEazEdKEagRweMWnU7ZjwGWFMObohCw_K7Qd2nm3zWM78lVjgyy_zsmcat2dfxgWgbzB9qaugCNy7hQiYDCvT-fV_pR6SymmKJWsTRzGbPG_fz0lls0DNPrrK_jzfngw-ri-3_9h3XA) or open [Preview.html](Firefox/Preview.html) locally to inspect the palette. The theme is optional and does not include wallpaper, bookmarks or a browser profile.

For a temporary test, open `about:debugging#/runtime/this-firefox`, choose **Load Temporary Add-on**, and select [manifest.json](Firefox/manifest.json). The unsigned theme is removed when Firefox restarts.

## Remove

Unload the skins in Rainmeter, then remove the installed `SideStageOrchid` or `SideStageOrchid4k` folder. The Firefox theme and FancyZones layout are managed separately.
