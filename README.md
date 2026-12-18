# SideStage Orchid

A Windows 11 second-monitor dashboard for Rainmeter 5. Keep a video on the left and chat on the right, with music controls, a volume mixer and system stats visible below. The matching Firefox theme uses orchid pink, peach and deep plum.

## Set up the dashboard

1. Install [Rainmeter](https://www.rainmeter.net/). For window snapping, install [PowerToys](https://github.com/microsoft/PowerToys).
2. Download this repository with **Code → Download ZIP**, extract it, and copy only the inner `SideStageOrchid` folder into your Rainmeter `Skins` directory. Move any previous copy outside `Skins` first. Preserve custom team, weather and game settings.
3. In Rainmeter, choose **Refresh all**, then load **SideStageOrchid → Layout1120 → Setup.ini**. Click **Load all widgets with Network** once.
4. If your second screen begins at Windows coordinates (1920, 0), click **Align on right display**. Otherwise drag each widget into place using the table below. Close setup when done.

The mixer and hardware panels launch local Windows PowerShell helpers. Review [Mixer.ps1](SideStageOrchid/Mixer/Mixer.ps1), [OrchidCore.cs](SideStageOrchid/Mixer/OrchidCore.cs) and [Sensors.ps1](SideStageOrchid/Hardware/Sensors.ps1) before loading. The mixer compiles the included C# source locally.

## Window layout

Designed for a landscape 1920 × 1080 display at 100% scaling with no taskbar on that display. Coordinates start at the top left of that display. Create **only the first two rows** as zones in the FancyZones Canvas editor. Hold Shift while dragging a window into its zone.

| Window or widget | X | Y | Width | Height |
|---|---:|---:|---:|---:|
| Firefox (YouTube) / Spotify | 0 | 0 | 1120 | 760 |
| Discord / ChatGPT | 1120 | 0 | 800 | 900 |
| Switchable strip | 0 | 760 | 1120 | 50 |
| Hardware | 0 | 810 | 1120 | 50 |
| Music | 0 | 860 | 624 | 220 |
| Mixer | 624 | 860 | 496 | 220 |
| Clock and weather | 1120 | 900 | 800 | 180 |

### Restore and switch windows with FancyZones

1. Open **PowerToys → FancyZones**. Apply the two-zone Canvas layout above to your second display.
2. Under **Window behavior**, enable **Move newly created windows to the last known zone** and turn off **Move newly created windows to the current active monitor** for this setup.
3. Hold **Shift** and drag each window by its title bar until its zone highlights. Drop Firefox and Spotify into the left zone, then Discord and ChatGPT into the right zone.
4. Focus a window and press **Win + Page Up** or **Win + Page Down** to cycle through windows snapped to that zone. Fully quit and reopen the apps to test automatic placement.

For on-demand use, start PowerToys at sign-in and open the four apps as needed. If switching fails even though the windows look aligned, Shift-drag both windows into the same zone again. [PowerToys Workspaces](https://learn.microsoft.com/en-us/windows/powertoys/workspaces) can restore window positions without snapping them, and [FancyZones switching](https://learn.microsoft.com/en-us/windows/powertoys/fancyzones) requires snapped windows.

### Fix Discord opening past the right edge

If Discord already fits, skip this step. On the tested setup, Discord saved a width of 940 pixels for the 800-pixel zone. The following workaround restored the window controls and keyboard switching.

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

Unload the skins in Rainmeter, then remove the SideStageOrchid folder. The Firefox theme and FancyZones layout are managed separately.
