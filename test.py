"""Run the JVM regression suite without an Android app, APK or device."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import urllib.request

ROOT = Path(__file__).resolve().parent
os.chdir(ROOT)
target = ROOT / ".test-build"
if target.exists():
    assert target.resolve().parent == ROOT
    shutil.rmtree(target)
target.mkdir()
cache = ROOT / ".build-deps"
cache.mkdir(exist_ok=True)
dependencies = json.loads((ROOT / "build-support/dependencies.json").read_text(encoding="utf8"))
classpath = []
for dependency in dependencies:
    if dependency.get("scope") != "test":
        continue
    jar = cache / dependency["name"]
    if not jar.exists():
        with urllib.request.urlopen(dependency["url"], timeout=60) as response:
            jar.write_bytes(response.read())
    if hashlib.sha256(jar.read_bytes()).hexdigest() != dependency["sha256"]:
        raise RuntimeError("Dependency checksum mismatch: " + dependency["name"])
    classpath.append(str(jar))

package = ROOT / "core/java/eu/kanade/tachiyomi/animeextension/pt/tomatobr"
sources = [ROOT / name for name in ["Titles.java", "Edition.java", "Live.java"]]
sources += [package / (name + ".java") for name in [
    "TitleMatcher", "TomatoLoginProtocol", "TomatoCache", "TomatoFeed",
    "TomatoAudio", "TomatoEpisodeRows",
]]
sources += sorted((ROOT / "tests").glob("*.java"))
subprocess.run([
    "javac", "-encoding", "UTF-8", "--release", "8",
    "-cp", os.pathsep.join(classpath), "-d", str(target),
    *map(str, sources),
], check=True)
for test in ["TitleTest", "EditionTest", "LiveTest", "CoreTest"]:
    subprocess.run([
        "java", "-cp", os.pathsep.join([str(target)] + classpath),
        "eu.kanade.tachiyomi.animeextension.pt.tomatobr." + test,
    ], check=True)
