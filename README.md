# Drunken Goddess Reflux — Kikuri Replacement Mod

Replaces Fam (Femme Soule) with Kikuri in **Drunken Goddess Reflux** (*PUKEY GODDESS SHOT TRICK*, Steam build 1.0.1).

![In-game preview](assets/preview.jpg)

## What is included (replacement files only)

No original game files are redistributed.

- **Unreal patch files** (attached to [Releases](https://github.com/chelij/dgr-kikuri-mod/releases/tag/v1.0.0) as `Kikuri-Endings.zip`, verified via `SHA256SUMS`):
  - `PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.pak`
  - `PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.ucas`
  - `PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.utoc`
  - Contains 56 replacement character videos and 221 cooked assets (bar sprites, scoreboard expressions, character textures, aligned lip-sync mouth overlays, dialogue illustrations, and ending thumbnails).
  - **Unchanged parts:** The opening intro video, battle trick panels, battle cards, rule/coin HUD icons, and a few minor event stills remain original.
- **UE4SS Lua mods** (in [`mods/`](mods/)):
  - `KikuriSelection`: lowers the character plane by 14 units during shot selection and restores it for the toast.
  - `KikuriDialogue`: enlarges/lifts bar dialogue portraits (`1.29x`, `+9.4 Z`) and hides the duplicate background bar sprite during bar dialogue.
  - Why Lua is kept: Fam's idle/dialogue animation data assets and bar billboard are shared across non-dialogue scenes and story events, so runtime framing avoids altering shared cameras, event scripts, or sublevels.

## One-click install / uninstall

### Windows
1. Download or clone this repository (Code -> Download ZIP, then extract).
2. Double-click **`install.bat`** to install.
   - Auto-detects your Steam installation of `PUKEY_GODDESS_SHOT_TRICK`.
   - Downloads `Kikuri-Endings.zip` from Releases and verifies SHA-256 checksums.
   - Installs official [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) if not already present.
   - Installs `KikuriSelection` and `KikuriDialogue`.
3. Double-click **`uninstall.bat`** at any time to revert to vanilla.
   - Removes only this mod's `_1_P` patch files and Lua mods (and removes UE4SS only if `install.bat` installed it).

### Linux / Steam Deck (Proton)
1. Clone or download this repository, then run:
   ```bash
   chmod +x install.sh uninstall.sh
   ./install.sh
   ```
2. In Steam, open **Properties -> General -> Launch Options** for *Drunken Goddess Reflux* and set:
   ```
   WINEDLLOVERRIDES="dwmapi=n,b" %command%
   ```
3. To uninstall and restore vanilla:
   ```bash
   ./uninstall.sh
   ```

## Manual installation

1. Download `Kikuri-Endings.zip` from the [v1.0.0 Release](https://github.com/chelij/dgr-kikuri-mod/releases/tag/v1.0.0) and extract the three `PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.{pak,ucas,utoc}` files into:
   ```
   <GameDir>/PUKEY_GODDESS_SHOT_TRICK/Content/Paks/
   ```
2. Install [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) into `<GameDir>/PUKEY_GODDESS_SHOT_TRICK/Binaries/Win64/`.
3. Copy `mods/KikuriSelection` and `mods/KikuriDialogue` into:
   ```
   <GameDir>/PUKEY_GODDESS_SHOT_TRICK/Binaries/Win64/ue4ss/Mods/
   ```
