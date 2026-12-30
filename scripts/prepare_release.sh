#!/usr/bin/env bash
# Build and package the committed Android assignment release.
set -euo pipefail

root="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
cd "$root"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Commit or resolve your working-tree changes before packaging." >&2
  exit 1
fi

if ! command -v flutter >/dev/null; then
  echo "Flutter must be available on PATH." >&2
  exit 1
fi

destination="${1:-$HOME/Downloads/sharif-rush-submission}"
mkdir -p "$destination"
destination="$(cd "$destination" && pwd -P)"
if [[ "$destination" == "$root" || "$destination" == "$root/"* ]]; then
  echo "Choose a destination outside the source repository." >&2
  exit 1
fi

# Stop on any failed check or build. Stage new outputs in a temporary directory
# so a failed build cannot replace an existing release APK or source archive.
tmp="$(mktemp -d "$destination/.build.XXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT

flutter pub get
flutter analyze
flutter test
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk "$tmp/app-release.apk"

# The PDF requires cleaning before source compression. Archive HEAD rather
# than blindly zipping the working tree: this preserves tracked assets and
# the lockfile while excluding untracked caches, APKs and machine-local keys.
flutter clean
if [[ -n "$(git status --porcelain)" ]]; then
  echo "Flutter modified tracked files. Review and commit them, then rerun." >&2
  exit 1
fi

git archive --format=zip --prefix=sharif-rush/ \
  --output="$tmp/sharif-rush-source.zip" HEAD
cp README.md "$tmp/README.md"
cp assets/CREDITS.md "$tmp/ASSET-CREDITS.md"
git rev-parse HEAD > "$tmp/commit.txt"

for file in app-release.apk sharif-rush-source.zip README.md ASSET-CREDITS.md commit.txt; do
  mv -- "$tmp/$file" "$destination/$file"
done

# Preserve a student's previously entered video link if packaging is repeated.
if [[ ! -e "$destination/links.txt" ]]; then
  cp docs/submission-links.txt "$destination/links.txt"
fi

printf '\nRelease files are in: %s\n' "$destination"
printf '%s\n' 'Next: install the APK, record the MP4, fill links.txt, and create the final submission ZIP.'
