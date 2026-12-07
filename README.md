# Streets of Rage 4 — PS5 DualSense fix for Linux (Proton / Wine)

**Symptom:** on Linux (Heroic, Lutris, Steam with Proton, …) an Xbox controller works in
Streets of Rage 4, but a **PS5 DualSense** does nothing, even though the system detects it
and it works in other games.

**Cause:** the game ships an old Windows **SDL2 2.0.9** (`SDL2.dll`, from 2018), which it uses
through FNA to read controllers. DualSense support was only added in **SDL 2.0.14**. Proton
gives Sony controllers to the game as raw HID devices, so the old SDL sees a device it doesn't
recognise and ignores it. Xbox pads work because Wine presents them as XInput.

**Fix:** replace the game's `SDL2.dll` with a current official SDL2 build (2.32.10). FNA works
with newer SDL2 versions. Nothing else needs changing: no environment variables, no Steam Input.

## Usage

```bash
git clone <this repo> && cd sor4-dualsense-linux-fix
chmod +x fix-sor4-dualsense.sh
./fix-sor4-dualsense.sh "/path/to/Streets of Rage 4"
```

The script:
1. finds the folder containing `SOR4.exe` + `SDL2.dll` (GOG: `x64.gog/`),
2. downloads `SDL2-2.32.10-win32-x64.zip` from the
   [official libsdl-org release](https://github.com/libsdl-org/SDL/releases/tag/release-2.32.10)
   and checks its SHA-256,
3. backs up the original as `SDL2.dll.orig`, then installs the new DLL.

Undo:

```bash
./fix-sor4-dualsense.sh --revert "/path/to/Streets of Rage 4"
```

A store "verify files" or reinstall also puts the old DLL back. Re-run the script afterwards.

### Manual alternative

Download `SDL2-2.32.10-win32-x64.zip` from the link above, then copy its `SDL2.dll` over the one
next to `SOR4.exe`, keeping a backup of the original.

## Tested on

| | |
|---|---|
| Game | Streets of Rage 4, **GOG** build (bundled SDL2 2.0.9) |
| Launcher | Heroic (umu-launcher), GE-Proton 11-1 |
| OS | Arch Linux, kernel 7.4 |
| Controller | DualSense, Bluetooth, `hid-playstation` driver |

**Not tested:** the Steam version (Steam Input usually translates the pad there anyway), and
DualShock 4 / DualSense Edge.

## Notes

- The game files are not modified apart from `SDL2.dll`. This repo does not include any game
  files or SDL binaries; the script downloads SDL from upstream.
- SDL2 is licensed under the zlib license.
- The same cause may apply to other older FNA/SDL2 games. Check the bundled version with
  `strings -el SDL2.dll | grep -A1 FileVersion`.
