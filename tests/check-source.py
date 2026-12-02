"""Check the patched upstream tree without building the APK."""
from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET

root = Path(sys.argv[1])
expected = (Path(__file__).resolve().parents[1] / "patches/modified-files.txt").read_text().splitlines()
changed = subprocess.check_output(["git", "-C", str(root), "diff", "--name-only", "HEAD"], text=True).splitlines()
assert changed == expected, "Unexpected modified file set"
for f in changed:
    if f.endswith(".xml"):
        ET.parse(root / f)
assert 'applicationId = "tech.sejerlaenner.offthekeys"' in (root / "app/build.gradle.kts").read_text()
registry = next(root.glob("lib/dictate-core/**/ProviderRegistry.kt"))
assert "/* Offthekeys: no CLOUD */ OPENAI, GROQ," in registry.read_text()
assert "Offthekeys modifications" in (root / "app/src/main/assets/license/project_license.txt").read_text()
assert 'projectVersionCode=143' in (root / "gradle.properties").read_text()
assert 'https://offthekeys-disabled.invalid/v1/' in registry.read_text()
assert 'fun runtimePreset' in registry.read_text()
assert 'fun isDisabledCloudHost' in registry.read_text()
manifest = (root / "app/src/main/AndroidManifest.xml").read_text()
assert 'android:name="com.android.vending.BILLING" tools:node="remove"' in manifest
print(f"Verified {len(changed)} modified files, XML, package ID, provider registry and in-app notices")
