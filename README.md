# WA Tab Compatibility Fix — R1 (experimental)

Standalone jailbreak compatibility shim for WALegacy 1.0.9 on iPad Air 1 (iPad4,1), iOS 12.5.8, ARM64, rootful Chimera. It does not contain, modify or re-sign any WALegacy files. Not affiliated with WALegacy or WhatsApp.

## Why
Three supplied crash reports agree on an uncaught Objective-C exception during app startup at the same executable offset, 0x5d18. The missing UIImage selector is `_selectedTabBarItemImageWithTintColor:metrics:style:forScreenScale:`. The official package reports SDK 6.1, so a legacy UIKit branch is a plausible cause. Other injected tweaks may be involved.

This shim adds a fallback for the observed missing selector only if absent. It tints the existing icon using public UIKit/CoreGraphics drawing. It intentionally does not read the remaining private selector arguments, whose ABI metadata could not be verified. The workaround is not a confirmed fix; further selectors or startup failures may surface. Tab icons may differ visually.

## First: isolate tweaks
Before installing, try launching WALegacy with other tweaks disabled just for that app (libhooker Configurator, if available). If it launches, the original crash might be a tweak conflict and you may not need this workaround. If using this package, allow WATabFix injection into WALegacy and disable other injected tweaks there for the first test. Do not disable injection for the entire app if you want this fix to load.

## Build
This archive is source, not a compiled DEB. No iOS compiler was available in the creation workspace. Static checks passed, but compiling and hardware testing are still required.

GitHub:
1. Create an empty repository and upload the CONTENTS of this directory, including hidden .github/workflows/build.yml.
2. Open Actions > Build rootful iOS 12 package > Run workflow (or wait for the push build).
3. Download artifact WATabFix-R1-rootful-arm64 and extract the .deb.

Local, with a working Theos installation:
```sh
python3 tests/check.py
make package FINALPACKAGE=1
```

## Install
1. Keep the original WALegacy 1.0.9 installed.
2. Transfer the compiled .deb to the iPad and install it with Filza or Sileo.
3. Force-close WALegacy, then open it again. Respring if necessary.
4. If it crashes, look for a new WALegacy .ips in the crash reporter directory and use Filza search for watabfix-status.txt to confirm whether the shim loaded. Do not share account keys, message databases or QR codes.

## Rollback
Remove WA Tab Compatibility Fix in Sileo and force-close/reopen WALegacy. It does not replace any application binaries or change global UIKit outside the target process. The original app and its data are left alone; the optional status marker is the only file created in its Documents directory.

## Limitations
R1 is a narrow startup workaround, not a WhatsApp protocol fix. No live device test was run. The long-term fix belongs in the original app's SDK metadata and tab image handling. The independent shim is supplied as-is.
