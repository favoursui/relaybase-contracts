#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || ! "${1:-}" =~ ^g1[023456789acdefghjklmnpqrstuvwxyz]{38}$ ]]; then
  echo "Usage: bash scripts/prepare-onyx.sh <public g1 wallet address>" >&2
  exit 2
fi

address="$1"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$root/.deploy/$address"
if [[ -e "$out" || -L "$out" ]]; then
  echo "Deployment directory already exists: $out" >&2
  exit 1
fi
mkdir -p "$out"
cp "$root/gnowork.toml" "$out/"

for realm in registry demo; do
  mkdir "$out/$realm"
  cp "$root/$realm/"*.gno "$out/$realm/"
  sed "s|gno.land/r/relaybase/$realm|gno.land/r/$address/$realm|" \
    "$root/$realm/gnomod.toml" > "$out/$realm/gnomod.toml"
  mkdir "$out/$realm/filetests"
  for testfile in "$root/$realm/filetests/"*_filetest.gno; do
    sed "s|gno.land/r/relaybase/|gno.land/r/$address/|g" \
      "$testfile" > "$out/$realm/filetests/${testfile##*/}"
  done
done

printf 'Prepared local deployment copies at %s\n' "$out"
printf 'Registry: gno.land/r/%s/registry\nDemo: gno.land/r/%s/demo\n' "$address" "$address"
printf 'Network: onyx-1\nRPC: https://rpc.onyx.testnets.gno.land:443\n'
printf 'Review the module paths and verify the address in gnokey before signing. No transactions were sent.\n'
printf '\nAfter deploying, check both packages on Onyx GPAS:\n'
for realm in registry demo; do
  printf 'https://gpas.onyx.testnets.gno.land/?path=gno.land/r/%s/%s\n' "$address" "$realm"
done
printf 'Verify the published testnet registry at https://onyx.testnets.gno.land/r/%s/registry\n' "$address"
