# Create a new release

```bat
tools\release_create.bat            :: full release
tools\release_create.bat --dry-run  :: preview, changes nothing
tools\release_create.bat --internal :: internal build: no release notes, tagged as INTERNAL
```

Configured by `tools/release_create.ini` and run by `release-tool create`. It:

1. writes `release_notes/<version>/en.json` if it is missing,
2. bumps the version (`tools\version_increment.bat`),
3. translates the notes (`tools\translator_release_notes.bat`),
4. builds (`build_release.bat`); a failed build rolls the version back,
5. uploads the installer and the notes by FTP,
6. commits, tags and pushes. The tag is the plain version, e.g. `0.5.0`,
7. creates the GitHub Release and attaches the installer.

Nothing is asked: the launcher passes `--yes`. This also applies to `--internal`, which then
uploads the internal build to the website. Remove `--yes` from the launcher to be asked again.

The commit uses `git add -A`: commit or stash unrelated changes first.

## Local files (gitignored)

- `tools\config.bat`: copy `tools\config_example.bat`. Checkout paths and signing profile.
- `tools\publish_settings.ini`: copy `tools\publish_settings_example.ini`. The FTP login
  comes from the named profile in `release-tool\ftp_profiles.ini`.

`gh auth login` is needed once for the GitHub step.

## Version

`version.txt` holds the last shipped version. Each release bumps the last number.
`tools\version_get.bat` prints it, `tools\version_decrement.bat` undoes a bump.

To start a new minor version, set the last number to `-1`: `0.6.-1` ships `0.6.0`.

## Release notes

Write only `release_notes/<version>/en.json`. The other languages are generated.

```json
{
    "version": "0.5.0",
    "date": "YYYY-MM-DD",
    "title": "Short headline",
    "notes": ["New: something added", "Improved: something better", "Fixed: something repaired"]
}
```

`title` is required: the GitHub step fails without it. The app has no release notes view.

## Build

`build_release.bat` compiles the script, signs `KeyboardScreenshot.exe`, packs it with RapidOCR
into `release\FastKeyboardScreenshotSetup.exe` (`installer/setup.nsi`) and signs the installer.
The installer only exists after a complete build. Needs [NSIS](https://nsis.sourceforge.io/).

The installer needs no admin rights and installs to `%LOCALAPPDATA%\FastKeyboardScreenshot`.
The app writes `settings.ini` and `screenshots\` there; updates and uninstall keep both.
A new file in `bin\` must also be added to the uninstall section of `installer/setup.nsi`.

## Retry an upload without rebuilding

```bat
tools\publish_release.bat [previous-online-version]
```

Without the argument it uses `tools\previous_version.txt`, written by the last release run.
The file online now is archived to `versions/<previous-online-version>/`.
