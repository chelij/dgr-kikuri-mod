#!/usr/bin/env bash
set -euo pipefail

MARKER_NAME=".installed-by-dgr-kikuri-mod"
GAME_DIR=""

usage() {
  cat <<EOF
Usage: $(basename "$0") [--game-dir <path>]

One-click uninstaller for the Kikuri replacement mod.
Removes only files installed by this mod and leaves original game files untouched.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --game-dir) GAME_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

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
MODS_DIR="$BIN_DIR/ue4ss/Mods"

rm -f \
  "$PAKS_DIR/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.pak" \
  "$PAKS_DIR/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.ucas" \
  "$PAKS_DIR/PUKEY_GODDESS_SHOT_TRICK-Windows_1_P.utoc"
echo "Removed Unreal patch files from $PAKS_DIR"

rm -rf "$MODS_DIR/KikuriSelection" "$MODS_DIR/KikuriDialogue"
echo "Removed KikuriSelection and KikuriDialogue Lua mods"

if [[ -f "$BIN_DIR/ue4ss/$MARKER_NAME" ]]; then
  rm -rf "$BIN_DIR/ue4ss" "$BIN_DIR/dwmapi.dll"
  echo "Removed UE4SS (installed by this mod)"
elif [[ -d "$BIN_DIR/ue4ss" ]]; then
  echo "Kept pre-existing UE4SS installation intact."
fi

echo ""
echo "Done! Game restored to vanilla state."
