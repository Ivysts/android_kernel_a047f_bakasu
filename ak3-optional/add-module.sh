#!/usr/bin/env bash
# Make an opt-in copy of a kernel zip that also stages a root module.
# Usage: ak3-optional/add-module.sh <kernel.zip> <module.zip> <output.zip>
set -euo pipefail
[ $# -eq 3 ] || { echo "usage: $0 <kernel.zip> <module.zip> <output.zip>" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
kernel=$(realpath "$1"); module=$(realpath "$2"); out=$(realpath -m "$3")
[ "$out" != "$kernel" ] && [ ! -e "$out" ] || { echo "output must be a new file" >&2; exit 1; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

mkdir "$tmp/optional-module"
unzip -q "$module" -x 'META-INF/*' -d "$tmp/optional-module"
[ -f "$tmp/optional-module/module.prop" ] || { echo "module.prop missing" >&2; exit 1; }
# Files are only copied, so modules that need an install step are not supported.
[ ! -e "$tmp/optional-module/customize.sh" ] || { echo "modules with customize.sh are not supported" >&2; exit 1; }
[ -z "$(find "$tmp/optional-module" -type l)" ] || { echo "symlinks are not supported" >&2; exit 1; }

unzip -q "$kernel" anykernel.sh -d "$tmp"
[ "$(grep -c '^write_boot;' "$tmp/anykernel.sh")" = 1 ] || { echo "unexpected anykernel.sh" >&2; exit 1; }
sed -i "/^write_boot;/r $here/hook.sh" "$tmp/anykernel.sh"

cp "$kernel" "$out"
(cd "$tmp" && zip -qr9 "$out" anykernel.sh optional-module)
echo "Wrote $out"
