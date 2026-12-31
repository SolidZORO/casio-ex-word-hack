#!/bin/zsh

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This helper currently supports macOS only." >&2
  exit 1
fi

output="$(ioreg -p IOUSB -l -w 0 2>/dev/null)"
matches="$(printf '%s\n' "$output" | awk '
  function emit() {
    if (block != "" &&
        tolower(block) ~ /(casio|cesg502|ex-word|0x07cf|0x6101|"idvendor" = 1999|"idproduct" = 24833)/)
      printf "%s", block
  }
  /^[[:space:]|+`-]*\+-o / {
    emit()
    block = $0 ORS
    next
  }
  {
    block = block $0 ORS
  }
  END { emit() }
')"

if [[ -z "$matches" ]]; then
  echo "No Casio / CESG502 USB device is currently visible."
  echo "Connect the dictionary in PC-link mode, then run this script again."
  exit 2
fi

echo "Captured at: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
echo "Matching USB device block(s):"
echo
printf '%s\n' "$matches"
