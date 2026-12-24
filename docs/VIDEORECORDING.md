# Video Recording Documentation

## Overview
Records a keyboard-selected screen region as an MP4 file. AutoHotkey has no video encoder, so the tool starts ffmpeg, which captures the screen (`gdigrab`) and encodes it (`libx264`). Recordings have no sound.

## Requirements
ffmpeg must be installed. It is not part of the release. The tool finds it through PATH, or through `FfmpegPath` in settings.ini. The build must include `gdigrab` and `libx264`.

## Usage
1. Press `Alt+Shift+Q`, then `v` to turn on video mode (press `v` again to turn it off)
2. Select the region: `Space` for both corners, `r` for the last region, or `a` for the active window
3. A border around the region shows that the recording is running
4. Press `Alt+Shift+Q` to stop

The video is saved as `yyyy_MM_dd_HH_mm_ss.mp4` in `ScreenshotFolder`. The file is copied to the clipboard. While the tooltip is visible, press `o` to open the video or `Esc` to dismiss the tooltip.

### Modifiers in video mode
| Key | Effect |
|-----|--------|
| `d` | Start after the 5 second delay |
| `1` / `2` / `3` | Scale the video to about 67% / 50% / 25% |
| `m` | Include the mouse cursor |
| `u` | Upload after stopping. Built-in FTP copies the URL to the clipboard |
| `f` | No effect, videos are always saved |
| `w`, `e`, `o` | Ignored (preview window, ShareX editor, OCR) |

The local file is kept after an upload.

## Files
| File | Purpose |
|------|---------|
| `lib/video.ahk` | Start and stop functions (functions only, included before `return`) |
| `lib/hotkeys.ahk` | `v` toggle, stop through `Alt+Shift+Q`, active window recording |
| `lib/screenshot.ahk` | `CreateScreenshot` starts a recording when `recordVideo` is 1 |
| `lib/image.ahk` | `UploadFile()`, shared with screenshots |
| `config.ahk` | Reads `FfmpegPath` |
| `FastKeyboardScreenshot.ahk` | Global variables, `CleanupAll()` ends a running recording |

## Global Variables
```ahk
recordVideo := 0      ; 1 = record instead of taking a screenshot, reset on each start
recordingPid := 0     ; Process ID of ffmpeg, 0 = not recording
recordingFile := ""   ; Full path of the current or last recording
ffmpegPath            ; Read from settings.ini in config.ahk
```

## Key Functions

### video.ahk
- `StartRecording(x1, y1, x2, y2)` - Starts ffmpeg for the region between the top left and bottom right corner
- `StopFfmpeg()` - Ends ffmpeg so that it finalizes the file. Does nothing when no recording is running
- `StopRecording()` - Stops, then uploads the file or copies it to the clipboard, and shows the tooltip

## Settings (settings.ini)
```ini
[General]
ScreenshotFolder=C:\Screenshots
FfmpegPath=C:\Tools\ffmpeg\bin\ffmpeg.exe
ActionTooltipDuration=5000
```
`FfmpegPath` defaults to `ffmpeg`, which is looked up in PATH.

Frame rate (30 fps) and quality (`-preset veryfast -crf 23`) are fixed in `StartRecording()`.

## Technical Notes

### Stopping ffmpeg
ffmpeg writes the MP4 index when it ends. Killing the process leaves an unplayable file. `StopFfmpeg()` therefore attaches to the hidden ffmpeg console and sends Ctrl+C. It kills the process only if it is still running after 10 seconds.

`recordingPid` can belong to a launcher instead of ffmpeg itself, for example a scoop shim. Ctrl+C reaches every process on the console, so this works too.

`CleanupAll()` also calls `StopFfmpeg()`. Exiting, reloading, and the automatic reload after a resolution change keep the file playable.

### Region limits
- The region is clamped to the virtual screen. `gdigrab` rejects regions outside the desktop, and maximized windows extend beyond it
- Width and height are rounded down to even numbers, which `yuv420p` requires
- Regions smaller than 16 pixels are rejected

## Troubleshooting
| Message | Cause |
|---------|-------|
| `Could not start ffmpeg` | ffmpeg is not in PATH, or `FfmpegPath` is wrong |
| `ffmpeg could not record this region` | ffmpeg ended within the first second. Check that the build includes `gdigrab` and `libx264` |
| `Recording failed, no video was saved` | The output file is missing or empty. Check that `ScreenshotFolder` is writable |
| `Region is too small to record` | Width or height is below 16 pixels |

## Known Limits
- A crash or power loss during a recording leaves an unplayable file
- Uploading blocks the tool until it finishes
- Monitors with different DPI scaling are not tested, the recorded region may be offset
