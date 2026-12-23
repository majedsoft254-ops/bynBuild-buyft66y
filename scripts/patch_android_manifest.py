from pathlib import Path
import re
p = Path("android/app/src/main/AndroidManifest.xml")
s = p.read_text(encoding="utf-8")
if "android.permission.INTERNET" not in s:
    s = re.sub(r"(<manifest\b[^>]*>)", r'\1\n    <uses-permission android:name="android.permission.INTERNET"/>', s, count=1)
if "android:usesCleartextTraffic" not in s:
    s = re.sub(r"<application\b", '<application android:usesCleartextTraffic="true"', s, count=1)
p.write_text(s, encoding="utf-8")
