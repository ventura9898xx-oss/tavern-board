#!/bin/sh
# Tavern Board — one-shot deploy to the Gno.land Onyx testnet.
#
# PREREQUISITE: the deployer key must be funded. Fund it once via the
# public faucet (captcha step, ~1 minute, human/browser only):
#   1. Open https://faucet.gno.land
#   2. Select the Onyx testnet, paste the address below, solve captcha, drip.
#   Deployer address: g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8
#
# This VM's egress requires an HTTP proxy that gnokey's RPC client ignores,
# so all gnokey traffic goes through a local JSON-RPC relay on
# 127.0.0.1:26657 (started below if not already running).
set -e

export PATH="$HOME/workspace/gno-tools/bin:$PATH"
export GNOROOT="$HOME/workspace/gno-tools/gno-src"
KEY_HOME="$HOME/workspace/gnome-tavern/.gnokey"
ADDR="g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8"
PKG="gno.land/r/$ADDR/tavernboard"
REMOTE="http://127.0.0.1:26657"
CHAIN="onyx-1"
cd "$HOME/workspace/gnome-tavern/realm"

# 0. Start the RPC relay if needed.
if ! curl -s -m 3 http://127.0.0.1:26657/status >/dev/null 2>&1; then
  nohup python3 /tmp/gno_rpc_relay.py >/tmp/gno_rpc_relay.log 2>&1 &
  sleep 1
fi

# 1. Sanity: tests + balance.
GNOROOT="$GNOROOT" gno test ./...
echo "Balance before deploy:"
gnokey query bank/balances/$ADDR -remote $REMOTE

# 2. Deploy the realm.
printf '\n' | gnokey maketx addpkg \
  -pkgpath "$PKG" -pkgdir . \
  -gas-fee 1000000ugnot -gas-wanted 10000000 \
  -chainid $CHAIN -remote $REMOTE \
  -home $KEY_HOME -insecure-password-stdin \
  -broadcast \
  tavern-dev

sleep 5

# 3. First signature on the board + a verification query.
printf '\n' | gnokey maketx call \
  -pkgpath "$PKG" -func "Sign" -args "First round is on me! The Tavern Board is open." \
  -gas-fee 1000000ugnot -gas-wanted 10000000 \
  -chainid $CHAIN -remote $REMOTE \
  -home $KEY_HOME -insecure-password-stdin \
  -broadcast \
  tavern-dev

sleep 5
echo "Board render:"
gnokey query vm/qrender -data "$PKG:" -remote $REMOTE || true
echo
echo "Live at: https://onyx.testnets.gno.land/r/$ADDR/tavernboard"
