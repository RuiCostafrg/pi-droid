#!/usr/bin/env bash
# Checks the LemmaScript proof of src/adb/action-repeats.ts and the Lean model of PowerObservationTracker, then
# replays the built tracker against the model. Needs Linux x64 or arm64, Node 24.20 or later, npm, curl and git,
# with `npm ci` and `npm run build` done first.
set -euo pipefail
cd "$(dirname "$0")/.."
version=0.0.14
if [ "$(pdd-kit --version 2>/dev/null)" != "pdd-kit $version" ]; then
  case "$(uname -sm)" in
    'Linux x86_64') arch=x64; digest=6d462302a821f026a0dcdb345d1c297eace6e797ae51c11e7634cc31f365e0ce ;;
    'Linux aarch64') arch=arm64; digest=9a1f9b809afe8d3f09228ca853fe617a36b893768c6ebe38a7204929aa087c67 ;;
    *) echo 'Run the proofs on Linux x64 or arm64.' >&2; exit 1 ;;
  esac
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL -o "$work/kit.tar.gz" \
    "https://github.com/githubnext/pdd-kit/releases/download/$version/pdd-kit-$version-linux-$arch.tar.gz"
  echo "$digest  $work/kit.tar.gz" | sha256sum --check
  tar xzf "$work/kit.tar.gz" -C "$work"
  (cd "$work/pdd-kit" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund)
  mkdir "$work/bin"
  printf '#!/bin/sh\nexec node %q "$@"\n' "$work/pdd-kit/bin/pdd-kit.mjs" > "$work/bin/pdd-kit"
  chmod +x "$work/bin/pdd-kit"
  PATH="$work/bin:$PATH"
fi

# LemmaScript: the generated Lean must match the TypeScript, and the trust gate builds and audits the proof.
pdd-kit tool lemmascript install
eval "$(pdd-kit tool env)"
lsc gen --backend=lean src/adb/action-repeats.ts
git diff --exit-code -- src/adb/action-repeats.def.lean
pdd-kit tool lemmascript trust src/adb/action-repeats.ts

# The power tracker model, its axiom audit, and the replay against the built TypeScript.
elan_home="${ELAN_HOME:-${PDD_KIT_TOOLS_HOME:-$HOME/.pdd-kit/tools}/lean/4.34.0}"
ELAN_HOME="$elan_home" "$elan_home/bin/lake" build Proofs power-tracker
node proofs/replay-power.mjs
