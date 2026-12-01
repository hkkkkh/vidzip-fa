#!/usr/bin/env python3
"""Close the local Maven mirror over parent/import POMs.

Gradle needs every <parent> and every BOM imported in
<dependencyManagement> to parse a POM. The mirror has many artifacts
whose parent POMs were never mirrored, so resolution fails on the
first missing parent and falls back to the network (which the JVM
cannot reliably reach here). This script walks every POM in the
mirror, finds referenced parent/import POMs that are missing, fetches
them with curl (the egress proxy works for curl), and repeats until
closure.

Usage: python3 tools/fill_mirror_parents.py [mirror_dir]
Default mirror: ~/workspace/yesplaymusic-android/local-maven
"""
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

MIRROR = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser(
    "~/workspace/yesplaymusic-android/local-maven")

NS = {"m": "http://maven.apache.org/POM/4.0.0"}
MAVEN_CENTRAL = "https://repo.maven.apache.org/maven2"
GOOGLE_MAVEN = "https://dl.google.com/dl/android/maven2"


def gav_path(group, artifact, version):
    return f"{group.replace('.', '/')}/{artifact}/{version}/{artifact}-{version}.pom"


def candidates(group, artifact, version):
    # Google-published artifacts live on Google Maven; everything else
    # on Maven Central. Try Central first, then Google.
    path = gav_path(group, artifact, version)
    if group.startswith(("com.android.", "androidx.", "com.google.android.")):
        return [f"{GOOGLE_MAVEN}/{path}", f"{MAVEN_CENTRAL}/{path}"]
    return [f"{MAVEN_CENTRAL}/{path}", f"{GOOGLE_MAVEN}/{path}"]


def fetch(url, dest):
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    r = subprocess.run(
        ["curl", "-s", "--max-time", "60", "-o", dest, "-w", "%{http_code}",
         url],
        capture_output=True, text=True)
    code = (r.stdout or "").strip()
    if code == "200" and os.path.getsize(dest) > 100:
        return True
    if os.path.exists(dest):
        os.remove(dest)
    return False


def refs_from_pom(path):
    """Yield (group, artifact, version) for <parent> and imported BOMs."""
    try:
        root = ET.parse(path).getroot()
    except Exception:
        return
    parent = root.find("m:parent", NS)
    if parent is not None:
        g = parent.findtext("m:groupId", namespaces=NS)
        a = parent.findtext("m:artifactId", namespaces=NS)
        v = parent.findtext("m:version", namespaces=NS)
        if g and a and v:
            yield (g, a, v)
    for dep in root.findall(
            ".//m:dependencyManagement/m:dependencies/m:dependency", NS):
        scope = dep.findtext("m:scope", namespaces=NS)
        typ = dep.findtext("m:type", namespaces=NS)
        if scope == "import" and typ == "pom":
            g = dep.findtext("m:groupId", namespaces=NS)
            a = dep.findtext("m:artifactId", namespaces=NS)
            v = dep.findtext("m:version", namespaces=NS)
            if g and a and v and "${" not in v:
                yield (g, a, v)


def main():
    fetched = 0
    failed = []
    for round_no in range(1, 11):
        missing = set()
        for dirpath, _dirs, files in os.walk(MIRROR):
            for f in files:
                if not f.endswith(".pom"):
                    continue
                for g, a, v in refs_from_pom(os.path.join(dirpath, f)):
                    dest = os.path.join(MIRROR, gav_path(g, a, v))
                    if not os.path.exists(dest):
                        missing.add((g, a, v, dest))
        if not missing:
            print(f"round {round_no}: mirror is closed, nothing missing")
            break
        print(f"round {round_no}: {len(missing)} missing parent/import POMs")
        still_missing = 0
        for g, a, v, dest in sorted(missing):
            ok = False
            for url in candidates(g, a, v):
                if fetch(url, dest):
                    ok = True
                    fetched += 1
                    print(f"  fetched {g}:{a}:{v}")
                    break
            if not ok:
                still_missing += 1
                failed.append(f"{g}:{a}:{v}")
                print(f"  FAILED  {g}:{a}:{v}")
        if still_missing == len(missing):
            print("no progress this round, stopping")
            break
    print(f"fetched {fetched} POMs")
    if failed:
        print(f"still missing ({len(failed)}):")
        for f in sorted(set(failed)):
            print(f"  {f}")


if __name__ == "__main__":
    main()
