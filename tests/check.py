from pathlib import Path
import plistlib
root = Path(__file__).resolve().parents[1]
f = plistlib.loads((root / "WATabFix.plist").read_bytes())
assert f == {"Filter": {"Bundles": ["com.andylabs.walegacy"]}}
source = (root / "TabFix.m").read_text()
assert "_selectedTabBarItemImageWithTintColor:metrics:style:forScreenScale:" in source
assert "class_getInstanceMethod" in source
assert "class_addMethod" in source
assert "method_exchangeImplementations" not in source
assert "com.andylabs.walegacy" in source
assert 'systemVersion.integerValue != 12' in source
assert '#import <UIKit/UIKit.h>' in source
make = (root / "Makefile").read_text()
assert "ARCHS = arm64" in make and ":12.0" in make
assert "THEOS_PACKAGE_SCHEME" not in make
assert "iphoneos-arm" in (root / "control").read_text()
print("Static scope, target, and selector checks passed.")
