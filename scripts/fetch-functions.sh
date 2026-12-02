#!/bin/sh
# Downloads the built `web` and `typst` function packages and unpacks each into
# functions/<name>/, the directory subako_function publishes.
#
# Sources: https://github.com/subako-ai/subako-function-examples
#   typescript/web, rust/typst
set -eu

cd "$(dirname "$0")/.."

fetch() {
  name=$1
  url=$2
  echo "fetching $name"
  tmp=$(mktemp)
  curl -fsSL -o "$tmp" "$url"
  # subako_function refuses any file besides the manifest, the module, and assets/.
  rm -rf "functions/$name"
  mkdir -p "functions/$name"
  tar -xzf "$tmp" -C "functions/$name"
  rm -f "$tmp"
}

fetch web 'https://drive.google.com/uc?export=download&id=1Xw_y6BPlj6B6_NvdiWaVR50cSW6T8KdQ'
fetch typst 'https://drive.google.com/uc?export=download&id=1vb73QRH5nsPvBKMPJW9mAtouxZ7saSZN'

ls functions/web functions/typst
