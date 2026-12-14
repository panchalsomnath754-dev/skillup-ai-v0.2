"""Android lint crashes while analysing some Firebase plugin sources
('NoSuchMethodError: java.util.List.removeLast()').
Lint is not part of the APK, so skip it for release builds."""
import pathlib

BLOCK = """
android {
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}
"""

added = []
for name in ("android/app/build.gradle.kts", "android/app/build.gradle"):
    p = pathlib.Path(name)
    if not p.exists():
        continue
    text = p.read_text()
    if "checkReleaseBuilds" in text:
        continue
    p.write_text(text + BLOCK)
    added.append(name)

print("release lint disabled in:", added if added else "nothing (already set)")
