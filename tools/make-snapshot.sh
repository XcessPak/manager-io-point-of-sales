#!/usr/bin/env bash
# Save a released version so it can be switched back to (downgrade).
#   tools/make-snapshot.sh <version> [commit]     e.g. tools/make-snapshot.sh 3.4 v3.4
# Writes versions/v<version>/index.html from <commit> (default HEAD) with the
# "Older version / Back to latest" banner added. Then add the version to
# POS_SNAPSHOTS at the top of index.html and commit both.
set -euo pipefail
cd "$(dirname "$0")/.."
ver="${1:?version, e.g. 3.4}"; rev="${2:-HEAD}"
out="versions/v$ver/index.html"
mkdir -p "versions/v$ver"
banner="$(sed "s/__POS_VERSION__/$ver/" tools/snapshot-banner.html)"
git show "$rev:index.html" | VER_BANNER="$banner" python3 -c '
import os, sys
s = sys.stdin.read()
i = s.rfind("</body>")
assert i >= 0, "no </body> found"
sys.stdout.write(s[:i] + os.environ["VER_BANNER"] + "\n" + s[i:])
' > "$out"
echo "wrote $out from $rev"
