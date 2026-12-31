#!/bin/zsh

set -euo pipefail

root="${0:A:h:h}"
source_dir="$root/build/libexword-src"

if [[ ! -d "$source_dir" ]]; then
  mkdir -p "$root/build"
  cp -R "$root/_GIT_IGNORE__/3rd_repo/libexword" "$source_dir"
  patch -d "$source_dir" -p1 < "$root/patches/libexword-modern-macos.patch"
fi

brew_prefix="$(brew --prefix)"
make -C "$root/build" -B BREW_PREFIX="$brew_prefix"
printf 'help\nexit\n' | "$root/build/exword" >/dev/null
echo "$root/build/exword"
