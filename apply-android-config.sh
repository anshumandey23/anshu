#!/usr/bin/env bash
# Runs in GitHub Actions after `npx cap add android`.
set -euo pipefail
APP=android/app
MANIFEST=$APP/src/main/AndroidManifest.xml
RES=$APP/src/main/res
VERSION_CODE="${VERSION_CODE:-1}"
VERSION_NAME="${VERSION_NAME:-1.0.$VERSION_CODE}"

# 1) Permissions
python3 - "$MANIFEST" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
perms = [
  '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
  '<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32" />',
  '<uses-permission android:name="android.permission.USE_EXACT_ALARM" />',
  '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />',
  '<uses-permission android:name="android.permission.VIBRATE" />',
  '<uses-permission android:name="android.permission.WAKE_LOCK" />',
]
add = "".join("    " + x + "\n" for x in perms if x not in s)
s = s.replace("</manifest>", add + "</manifest>")
open(p, "w", encoding="utf-8").write(s)
PY

# 2) Icons, generated from icon-foreground.png
python3 - "$RES" <<'PY'
import sys, os
from PIL import Image, ImageDraw
res = sys.argv[1]
fg0 = Image.open("icon-foreground.png").convert("RGBA")
BG = (15, 13, 26, 255)
sizes = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216), "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
for d, (l, f) in sizes.items():
    p = os.path.join(res, "mipmap-" + d); os.makedirs(p, exist_ok=True)
    fg_l = fg0.resize((l, l), Image.LANCZOS)
    full = Image.new("RGBA", (l, l), BG); full.alpha_composite(fg_l)
    full.save(os.path.join(p, "ic_launcher.png"))
    m = Image.new("L", (l, l), 0); ImageDraw.Draw(m).ellipse([0, 0, l - 1, l - 1], fill=255)
    rnd = Image.new("RGBA", (l, l), (0, 0, 0, 0)); rnd.paste(full, (0, 0), m)
    rnd.save(os.path.join(p, "ic_launcher_round.png"))
    fg0.resize((f, f), Image.LANCZOS).save(os.path.join(p, "ic_launcher_foreground.png"))
PY
echo '<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0F0D1A</color>
</resources>' > "$RES/values/ic_launcher_background.xml"

# 3) Version number (goes up every build so updates install over old versions)
sed -i "s/versionCode 1/versionCode $VERSION_CODE/; s/versionName \"1.0\"/versionName \"$VERSION_NAME\"/" $APP/build.gradle

# 4) Dark status/navigation bars
STYLES=$RES/values/styles.xml
if ! grep -q "statusBarColor" "$STYLES"; then
  sed -i 's#<style name="AppTheme.NoActionBar" parent="Theme.AppCompat.DayNight.NoActionBar">#&\n        <item name="android:statusBarColor">\#0F0D1A</item>\n        <item name="android:navigationBarColor">\#0F0D1A</item>#' "$STYLES"
fi
echo "Android config applied (versionCode=$VERSION_CODE)"
