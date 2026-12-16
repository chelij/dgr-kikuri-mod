# Drunken Goddess Reflux — Kikuri Mod

Replaces Fam (Femme Soule) with Kikuri in **Drunken Goddess Reflux** (*PUKEY GODDESS SHOT TRICK*, Steam version 1.0.1).

![In-game preview](assets/preview.jpg)

## How to Install

### Windows
1. Click the green **Code** button at the top of this page, then click **Download ZIP**.
2. Right-click the downloaded ZIP file and choose **Extract All...**.
3. Open the extracted folder and double-click **`install.bat`**.

The installer automatically finds your Steam game folder and sets everything up for you.

**To uninstall (go back to the original game):** double-click **`uninstall.bat`**.

---

### Linux / Steam Deck
1. Download and extract this repository (or clone it), open a terminal in that folder, and run:
   ```bash
   chmod +x install.sh uninstall.sh
   ./install.sh
   ```
2. In Steam, right-click **Drunken Goddess Reflux** → **Properties** → **General** → **Launch Options**, and paste:
   ```
   WINEDLLOVERRIDES="dwmapi=n,b" %command%
   ```

**To uninstall:** run `./uninstall.sh` in the same folder.

## What Is Changed

- **Replaced with Kikuri:** character animations, bar sprites, dialogue portraits, lip-sync mouths, scoreboard expressions, and ending thumbnails.
- **Not changed (still original):** opening video, trick panels, battle cards, HUD rule/coin icons, and a few minor event stills.

## Notes

- This repository only includes mod replacement files — no original game files are redistributed.
- The installer automatically downloads the mod files from [Releases](https://github.com/chelij/dgr-kikuri-mod/releases/tag/v1.0.0) and installs [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) if you don't already have it.
- Uninstalling removes only the files added by this mod.
