#!/usr/bin/env bash
# Streets of Rage 4: make a PS5 DualSense controller work on Linux (Proton/Wine).
# Replaces the game's bundled SDL2 2.0.9 (no DualSense support) with official SDL2 2.32.10.
#
# Usage:
#   ./fix-sor4-dualsense.sh "/path/to/Streets of Rage 4"          # apply
#   ./fix-sor4-dualsense.sh --revert "/path/to/Streets of Rage 4" # restore original DLL
set -euo pipefail

SDL_VER="2.32.10"
SDL_URL="https://github.com/libsdl-org/SDL/releases/download/release-${SDL_VER}/SDL2-${SDL_VER}-win32-x64.zip"
SDL_SHA256="6cf9706eefd0a4a06dc764007934d428afaf029fabdd408a9e646048c91e18fb"
BACKUP_NAME="SDL2.dll.orig"

die() { echo "error: $*" >&2; exit 1; }

revert=0
if [[ "${1:-}" == "--revert" ]]; then revert=1; shift; fi
[[ $# -eq 1 ]] || die "usage: $0 [--revert] \"/path/to/Streets of Rage 4\""

# Find the folder that holds SOR4.exe + SDL2.dll (GOG: x64.gog/, Steam: usually x64/).
game_dir=""
while IFS= read -r -d '' exe; do
  d=$(dirname "$exe")
  if [[ -f "$d/SDL2.dll" ]]; then game_dir=$d; break; fi
done < <(find "$1" -maxdepth 3 -iname 'SOR4.exe' -print0)
[[ -n "$game_dir" ]] || die "could not find SOR4.exe next to SDL2.dll under: $1"
echo "Game folder: $game_dir"

if (( revert )); then
  [[ -f "$game_dir/$BACKUP_NAME" ]] || die "no backup ($BACKUP_NAME) found; nothing to revert"
  mv -f "$game_dir/$BACKUP_NAME" "$game_dir/SDL2.dll"
  echo "Restored the original SDL2.dll."
  exit 0
fi

for cmd in curl unzip sha256sum; do command -v "$cmd" >/dev/null || die "missing required tool: $cmd"; done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading SDL2 ${SDL_VER} (official libsdl-org release)..."
curl -fsSL -o "$tmp/sdl.zip" "$SDL_URL"
echo "${SDL_SHA256}  $tmp/sdl.zip" | sha256sum -c --quiet - || die "checksum mismatch, aborting"
unzip -q "$tmp/sdl.zip" SDL2.dll -d "$tmp"

if [[ ! -f "$game_dir/$BACKUP_NAME" ]]; then
  cp -p "$game_dir/SDL2.dll" "$game_dir/$BACKUP_NAME"
  echo "Backed up original to $BACKUP_NAME"
fi
cp "$tmp/SDL2.dll" "$game_dir/SDL2.dll"
echo "Installed SDL2 ${SDL_VER}. Launch the game and press a button on the DualSense."
echo "Note: a 'verify files' / reinstall from your store will restore the old DLL; just re-run this script."
