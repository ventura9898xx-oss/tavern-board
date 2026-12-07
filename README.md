# 🍻 Tavern Board

**A community guestbook on Gno.land — with a reputation system baked in.**

Tavern Board is a single, self-contained Gno realm. Anyone can sign the
board with a short message; other visitors can *cheer* the signatures
they like. Signing and receiving cheers earn reputation points, and the
board renders itself as Markdown — newest signatures first, plus a
leaderboard of the most appreciated regulars — so it reads beautifully
in any Gno.land explorer with zero frontend code.

Built for the **Gnome Tavern Hackathon** (DoraHacks).

## Live deployment

- Network: **Gno.land testnet Onyx** (`onyx-1`)
- Realm path: `gno.land/r/g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8/tavernboard`
- Explorer: https://onyx.testnets.gno.land/r/g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8/tavernboard
- Status: unit tests pass (`gno test`, 7/7) and lint is clean; on-chain
  deployment runs via `../deploy.sh` as soon as the deployer key is funded
  from the public faucet (a one-time captcha step).

## How it works

| Action | Call | Effect |
| --- | --- | --- |
| Sign the board | `Sign("your message")` | Posts an entry (max 280 chars). Author earns **+1** reputation. |
| Cheer an entry | `Cheer(3)` | Cheers entry #3. Its author earns **+2** reputation. |
| Read the board | `Render("")` | Markdown front page: latest entries + leaderboard. |
| Read one entry | `Render("e/3")` | A single entry with its cheer count. |
| Check reputation | `Reputation(<address>)` | Points of any address. |

Rules that keep the board honest:

- You **cannot cheer your own** entry.
- You can cheer a given entry **only once**.
- Empty or over-long messages are rejected.

## Run it locally

Prerequisites: the Gno toolchain (this project is developed against
**gno v1.8.1**).

```sh
# Install the toolchain (precompiled binaries)
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
export PATH="$HOME/.gno/bin:$PATH"

# The precompiled binaries look for the Gno stdlibs under GNOROOT.
# Point it at a checkout of the matching release:
git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno.git ~/gno-src
export GNOROOT=~/gno-src

# Format, lint, and test the realm
cd realm
gno fmt ./...
gno lint ./...
gno test ./...
```

## Deploy to the Onyx testnet

> **This project's own deployment** is scripted end-to-end in
> [`deploy.sh`](deploy.sh): fund the deployer key once from the faucet,
> then run the script. The generic steps below work for anyone
> redeploying the realm under their own address.

```sh
export RPC=https://rpc.onyx.testnets.gno.land:443

# 1. Create a dedicated testnet key (never reuse it for real funds)
gnokey add tavern-dev
gnokey list   # note your g1... address

# 2. Fund it from the public faucet: https://faucet.gno.land
#    (paste the g1 address, select the Onyx testnet, submit)

# 3. Point the module path at your own address — on Onyx, permissionless
#    realm paths live under the deployer's g1 address:
#    in realm/gnomod.toml set:
#      module = "gno.land/r/<your-g1-address>/tavernboard"

# 4. Deploy
cd realm
gnokey maketx addpkg \
  -pkgpath "gno.land/r/<your-g1-address>/tavernboard" -pkgdir . \
  -gas-fee 5000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote $RPC tavern-dev

# 5. Sign the board and cheer an entry
gnokey maketx call \
  -pkgpath "gno.land/r/<your-g1-address>/tavernboard" \
  -func "Sign" -args "First round is on me!" \
  -gas-fee 2000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote $RPC tavern-dev
```

Your board is then live at
`https://onyx.testnets.gno.land/r/<your-g1-address>/tavernboard`.

## Project layout

```
realm/
  gnomod.toml          module path + Gno version
  tavernboard.gno      the realm: state, Sign/Cheer, Render, leaderboard
  tavernboard_test.gno unit tests (sign/cheer flow, validation, render)
```

## Why a guestbook?

Every community starts with a wall people write on. Tavern Board is the
smallest honest version of that wall on Gno.land: no tokens, no custody,
no admin keys — just signatures, cheers, and a reputation trail that any
other realm could later build on (event RSVPs, tavern games, community
polls). It is deliberately tiny so that every line can be read, tested,
and trusted.

## License

MIT
