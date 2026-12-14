"""Firebase Auth needs Android minSdk 23. Flutter's template ships a lower
default, so raise it before building. Handles both Groovy and Kotlin DSL."""
import pathlib
import re
import sys

changed = []
for name in ("android/app/build.gradle.kts", "android/app/build.gradle"):
    p = pathlib.Path(name)
    if not p.exists():
        continue
    text = p.read_text()
    new = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", text)
    new = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 23", new)
    new = re.sub(r"minSdk\s*=\s*\d+", "minSdk = 23", new)
    new = re.sub(r"minSdkVersion\s+\d+", "minSdkVersion 23", new)
    if new != text:
        p.write_text(new)
        changed.append(str(p))

if not changed:
    print("No minSdk line found - check android/app/build.gradle")
    sys.exit(1)
print("Set minSdk 23 in:", ", ".join(changed))


# Allow network access (fonts / external links). The app itself runs offline.
manifest = pathlib.Path("android/app/src/main/AndroidManifest.xml")
if manifest.exists():
    xml = manifest.read_text()
    if "android.permission.INTERNET" not in xml:
        xml = xml.replace(
            "<application",
            '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
            1,
        )
        manifest.write_text(xml)
        print("Added INTERNET permission")
