#!/usr/bin/env bash
# Add the opam packages of xen-api to packages/, in the version given as
# argument (a tag or a branch), by default the one in tools/xen-api-version.
# The packages are those that this version of xen-api has in its opam/
# directory, there is no list to maintain here.
#
# packages/ is only modified once everything has been downloaded.

set -euo pipefail

cd "$(dirname "$0")/.."

repo="https://github.com/xapi-project/xen-api"
version=${1:-$(cat tools/xen-api-version)}
archive="$repo/archive/$version.tar.gz"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl --fail --silent --show-error --location --retry 3 \
  --output "$tmp/xen-api.tar.gz" "$archive"
mkdir "$tmp/xen-api" "$tmp/packages"
tar -xzf "$tmp/xen-api.tar.gz" -C "$tmp/xen-api" --strip-components=1

for file in "$tmp"/xen-api/opam/*.opam; do
  name=$(basename "$file" .opam)
  dir="$tmp/packages/$name/$name.master"
  mkdir -p "$dir"
  # Some files of xen-api have a url field, for its master branch: replace it,
  # so that the sources always match the metadata
  sed '/^url {/,/^}/d' "$file" > "$dir/opam"
  printf 'url {\n  src: "%s"\n}\n' "$archive" >> "$dir/opam"
done

# Remove the packages of a previous version, some may no longer exist
previous=$(grep -lF "$repo/archive/" packages/*/*.master/opam || true)
for file in $previous; do
  dir=$(dirname "$file")
  rm -r "$dir"
  rmdir "$(dirname "$dir")" 2> /dev/null || true # other versions may remain
done

cp -r "$tmp"/packages/* packages/
count=$(find "$tmp/packages" -name opam | wc -l)
echo "Added $count packages from xen-api $version"
