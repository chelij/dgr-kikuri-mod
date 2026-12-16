#!/usr/bin/env bash
set -euo pipefail

REPO_SLUG="chelij/dgr-kikuri-mod"
RELEASE_TAG="v1.0.0"
PATCH_ZIP_NAME="Kikuri-Endings.zip"
PATCH_URL="https://github.com/${REPO_SLUG}/releases/download/${RELEASE_TAG}/${PATCH_ZIP_NAME}"
UE4SS_URL="https://github.com/UE4SS-RE/RE-UE4SS/releases/download/v4.0.0/UE4SS_v4.0.0.zip"
MARKER_NAME=".installed-by-dgr-kikuri-mod"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR=""
LOCAL_PATCH_ZIP=""

usage() {
  cat <<EOF
Usage: $(basename "$0") [--game-dir <path>] [--patch-zip <path>]

One-click installer for the Kikuri replacement mod (Drunken Goddess Reflux / PUKEY GODDESS SHOT TRICK).
  --game-dir <path>   Path to the Steam game folder (containing PUKEY_GODDESS_SHOT_TRICK/Content/Paks).
                      Auto-detected from Steam libraryfolders.vdf if omitted.
  --patch-zip <path>  Use a local Kikuri-Endings.zip instead of downloading from GitHub Releases.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --game-dir) GAME_DIR="$2"; shift 2 ;;
    --patch-zip) LOCAL_PATCH_ZIP="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "Error: '$1' is required." >&2; exit 1; }
}
require_cmd unzip
require_cmd sha256sum
if [[ -z "$LOCAL_PATCH_ZIP" ]]; then
  require_cmd curl
fi

detect_game_dir() {
  local candidates=(
    "$HOME/.local/share/Steam"
    "$HOME/.steam/steam"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
  )
  local libs=()
  for root in "${candidates[@]}"; do
    [[ -d "$root" ]] || continue
    libs+=("$root")
    local vdf="$root/steamapps/libraryfolders.vdf"
    if [[ -f "$vdf" ]]; then
      while IFS= read -r lib; do
        [[ -n "$lib" ]] && libs+=("$lib")
      done < <(grep -oE '"path"[[:space:]]+"[^"]+"' "$vdf" | sed -E 's/"path"[[:space:]]+"([^"]+)"/\1/' | sed 's/\\\\/\//g')
    fi
  done

  for lib in "${libs[@]}"; do
    local p="$lib/steamapps/common/PUKEY_GODDESS_SHOT_TRICK"
    if [[ -d "$p/PUKEY_GODDESS_SHOT_TRICK/Content/Paks" ]]; then
      printf '%s\n' "$p"
      return 0
    fi
  done
  return 1
}

if [[ -z "$GAME_DIR" ]]; then
  if GAME_DIR="$(detect_game_dir)"; then
    echo "Detected game directory: $GAME_DIR"
  else
    read -r -p "Enter path to PUKEY_GODDESS_SHOT_TRICK folder: " GAME_DIR
  fi
fi

# Allow passing either the Steam root or the inner PUKEY_GODDESS_SHOT_TRICK folder
if [[ -d "$GAME_DIR/PUKEY_GODDESS_SHOT_TRICK/Content/Paks" ]]; then
  INNER="$GAME_DIR/PUKEY_GODDESS_SHOT_TRICK"
elif [[ -d "$GAME_DIR/Content/Paks" ]]; then
  INNER="$GAME_DIR"
else
  echo "Error: Could not find Content/Paks under: $GAME_DIR" >&2
  exit 1
fi

PAKS_DIR="$INNER/Content/Paks"
BIN_DIR="$INNER/Binaries/Win64"
[[ -d "$BIN_DIR" ]] || { echo "Error: Could not find Binaries/Win64 under: $INNER" >&2; exit 1; }

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# 1. Obtain and verify patch ZIP
if [[ -n "$LOCAL_PATCH_ZIP" ]]; then
  PATCH_ZIP="$LOCAL_PATCH_ZIP"
elif [[ -f "$SCRIPT_DIR/$PATCH_ZIP_NAME" ]]; then
  PATCH_ZIP="$SCRIPT_DIR/$PATCH_ZIP_NAME"
else
  PATCH_ZIP="$TMP_DIR/$PATCH_ZIP_NAME"
  echo "Downloading $PATCH_ZIP_NAME from GitHub Releases..."
  curl -fL --progress-bar "$PATCH_URL" -o "$PATCH_ZIP"
fi

echo "Extracting and verifying Unreal patch files..."
mkdir -p "$TMP_DIR/patch"
unzip -q -o "$PATCH_ZIP" -d "$TMP_DIR/patch"
(cd "$TMP_DIR/patch" && sha256sum -c "$SCRIPT_DIR/SHA256SUMS")

cp -f "$TMP_DIR/patch/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.pak"  "$PAKS_DIR/"
cp -f "$TMP_DIR/patch/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.ucas" "$PAKS_DIR/"
cp -f "$TMP_DIR/patch/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.utoc" "$PAKS_DIR/"
echo "Installed 3 Unreal patch files into $PAKS_DIR"

# 2. Install official UE4SS if not already present
if [[ ! -f "$BIN_DIR/dwmapi.dll" || ! -f "$BIN_DIR/ue4ss/UE4SS.dll" ]]; then
  echo "UE4SS not found. Downloading official UE4SS v4.0.0..."
  require_cmd curl
  UE4SS_ZIP="$TMP_DIR/UE4SS.zip"
  curl -fL --progress-bar "$UE4SS_URL" -o "$UE4SS_ZIP"
  unzip -q -o "$UE4SS_ZIP" -d "$BIN_DIR"
  : > "$BIN_DIR/ue4ss/$MARKER_NAME"
  echo "Installed UE4SS into $BIN_DIR"
else
  echo "Existing UE4SS installation detected; leaving it intact."
fi

# 3. Install Lua framing/visibility mods
MODS_DIR="$BIN_DIR/ue4ss/Mods"
mkdir -p "$MODS_DIR"
rm -rf "$MODS_DIR/KikuriSelection" "$MODS_DIR/KikuriDialogue"
cp -a "$SCRIPT_DIR/mods/KikuriSelection" "$MODS_DIR/"
cp -a "$SCRIPT_DIR/mods/KikuriDialogue" "$MODS_DIR/"
echo "Installed KikuriSelection and KikuriDialogue into $MODS_DIR"

echo ""
echo "Done! Kikuri mod is installed."
echo "Linux / Steam Deck note: set Steam Launch Options for the game to:"
echo '  WINEDLLOVERRIDES="dwmapi=n,b" %command%'
