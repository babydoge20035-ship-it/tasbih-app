#!/usr/bin/env python3
"""Generate the Android project from app_config.json.

app_config.json is the single source of truth for the app. This script
scaffolds a stock Flutter Android project with flutter create, copies it in,
and applies the app name and version from the config so nothing has to be
edited by hand in the Android files.
"""
import json
import os
import pathlib
import re
import shutil
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
cfg = json.loads((ROOT / "app_config.json").read_text(encoding="utf-8"))

project_name = cfg.get("project_name", "tasbih")
org = cfg.get("org", "com.example")
app_name = cfg.get("app_name", project_name)
version = cfg.get("version", "1.0.0")

scaffold = pathlib.Path("/tmp/_flutter_scaffold")
if scaffold.exists():
    shutil.rmtree(scaffold)

subprocess.run(
    [
        "flutter", "create",
        "--platforms=android",
        "--org", org,
        "--project-name", project_name,
        str(scaffold),
    ],
    check=True,
)

target = ROOT / "android"
if target.exists():
    shutil.rmtree(target)
shutil.copytree(scaffold / "android", target)

manifest = target / "app" / "src" / "main" / "AndroidManifest.xml"
text = manifest.read_text(encoding="utf-8")
text = re.sub(r'android:label="[^"]*"', 'android:label="%s"' % app_name, text)
manifest.write_text(text, encoding="utf-8")

# Keep the pubspec version in step with the config.
pubspec = ROOT / "pubspec.yaml"
lines = pubspec.read_text(encoding="utf-8").splitlines()
for i, line in enumerate(lines):
    if line.startswith("version:"):
        lines[i] = "version: %s+1" % version
        break
pubspec.write_text("\n".join(lines) + "\n", encoding="utf-8")

print("android scaffold ready for %s (%s.%s)" % (app_name, org, project_name))
