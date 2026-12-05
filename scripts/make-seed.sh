#!/usr/bin/env bash
# Build a cloud-init NoCloud seed ISO for one lab.
#
#   scripts/make-seed.sh <lab> [--set-password] [--out DIR]
#
# <lab> is a folder name under labs/ (for example: troubleshooting).
# --set-password  asks for a password (input is hidden) and swaps it in for the
#                 example password before building. You can also export
#                 LAB_PASSWORD instead. Do not pass the password on the command line.
# --out DIR       where to write the seed (default: ./build)
set -euo pipefail

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-1}"; }

lab="${1:-}"; [ -n "$lab" ] && [ "$lab" != "-h" ] && [ "$lab" != "--help" ] || usage 0
shift
out="build"; ask=0
while [ $# -gt 0 ]; do
  case "$1" in
    --set-password) ask=1 ;;
    --out) out="${2:?--out needs a directory}"; shift ;;
    -h|--help) usage 0 ;;
    *) echo "unknown option: $1" >&2; usage 1 ;;
  esac
  shift
done

root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/labs/$lab/$lab.yaml"
[ -f "$src" ] || { echo "no such lab: $lab (looked for $src)" >&2; exit 1; }

dest="$out/$lab"
mkdir -p "$dest"
cp "$src" "$dest/user-data"

password="${LAB_PASSWORD:-}"
if [ "$ask" -eq 1 ] && [ -z "$password" ]; then
  read -rsp "New password for the lab user: " password; echo
  read -rsp "Repeat it: " again; echo
  [ "$password" = "$again" ] || { echo "passwords do not match" >&2; exit 1; }
fi

if [ -n "$password" ]; then
  command -v openssl >/dev/null || { echo "openssl is needed to hash the password" >&2; exit 1; }
  HASH="$(printf '%s' "$password" | openssl passwd -6 -stdin)" DEST="$dest/user-data" python3 - <<'PY'
import os, re
p = os.environ["DEST"]
s = open(p, encoding="utf-8").read()
s, n = re.subn(r"(password: ')\$6\$[^']*(')", lambda m: m.group(1) + os.environ["HASH"] + m.group(2), s)
if n != 1:
    raise SystemExit("expected exactly one password hash in the lab file, found %d" % n)
open(p, "w", encoding="utf-8").write(s)
PY
  echo "Password replaced. It is only stored as a SHA-512 hash in $dest/user-data."
else
  echo "Using the EXAMPLE password from the lab file. Change it (see README) unless this VM is throwaway and offline."
fi

printf 'instance-id: %s-%s\nlocal-hostname: lab\n' "$lab" "$(date +%s)" > "$dest/meta-data"

iso="$dest/seed.iso"
if command -v cloud-localds >/dev/null; then
  cloud-localds "$iso" "$dest/user-data" "$dest/meta-data"
elif command -v genisoimage >/dev/null; then
  genisoimage -quiet -output "$iso" -volid cidata -joliet -rock "$dest/user-data" "$dest/meta-data"
elif command -v xorriso >/dev/null; then
  xorriso -as mkisofs -quiet -output "$iso" -volid cidata -joliet -rock "$dest/user-data" "$dest/meta-data"
elif command -v mkisofs >/dev/null; then
  mkisofs -quiet -output "$iso" -volid cidata -joliet -rock "$dest/user-data" "$dest/meta-data"
else
  echo "No ISO tool found. Install one of: cloud-image-utils (cloud-localds), genisoimage, xorriso." >&2
  echo "user-data and meta-data are in $dest if you want to build the seed another way." >&2
  exit 1
fi
echo "Seed written to $iso (volume label: cidata)"
