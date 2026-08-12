# LordLooter

Single-player module for Mount & Blade II: Bannerlord. It acts as an extension for LordCaptor, allowing you to execute captive lords and loot their expensive battle equipment, balanced by custom penalties and item degradation mechanics.

## What it does

- **Execute & Loot**: Adds new "Execute & Loot Selected" and "Execute All & Loot" buttons directly into the LordCaptor prisoner management UI.
- **Dynamic Looting**: Scans and loots the actual battle equipment of the executed lord, stripping it so it is not duplicated and passed to their heir.
- **Balanced Economy**: Applies a 90% chance to severely degrade the looted equipment (making it Rusty, Tattered, Dented, etc., dynamically based on its material) to cut its market value. This prevents economic exploits while keeping the items useful.
- **Custom Penalties**: Executing lords for their gear disgusts your troops, triggering a -15 party morale penalty, and severely impacts your standing by applying a -20 influence penalty per execution.

## Release contents

The build scripts produce a self-contained module in the `dist/LordLooter` directory.

## Compatibility and dependencies

- Single-player only.
- **Requires LordCaptor**: This mod is an extension and completely depends on LordCaptor to function. LordCaptor must be loaded before LordLooter.
- Harmony is bundled in `bin/Win64_Shipping_Client` (if built manually) and used for patching the core game logic; do not install a separate copy for this module.
- Safe to add to or remove from existing saves.

## Build from WSL/Linux

You must provide the path to your Bannerlord installation using the `BANNERLORD_DIR` environment variable. With Mono installed, run:

```bash
chmod +x build-linux.sh
BANNERLORD_DIR="/path/to/Mount & Blade II Bannerlord" ./build-linux.sh
```

**Important note for WSL users:** Windows restricts executing `.dll` files generated or copied from WSL environments (Mark of the Web issue). After copying the module to your game directory on Windows, you must unblock the files. Open PowerShell and run:

```powershell
Get-ChildItem -Path "C:\Your\Path\To\Mount & Blade II Bannerlord\Modules\LordLooter" -Recurse | Unblock-File
```

## Build from Windows

Run the PowerShell script. If your game is not in the default Steam directory, specify the `-BannerlordDir` parameter:

```powershell
.\build-windows.ps1 -BannerlordDir "\path\to\Mount & Blade II Bannerlord"
```

## Install

Copy the contents of `dist/LordLooter` to:

```text
Mount & Blade II Bannerlord/Modules/LordLooter
```

Then enable **LordLooter** in the Bannerlord launcher, after the official single-player modules and after **LordCaptor**.
