# Third-party notices

## Stick RPG 2 / XGen Studios

- Original game: **Stick RPG 2 Director's Cut** — © XGen Studios, Inc.
- This project is an unofficial fan translation. It is not affiliated with, endorsed by, or sponsored by XGen Studios or Valve/Steam.
- The repository and release ZIP do not contain the original game executable, original SWFs, or complete XML files. The installer uses game files extracted from the player's own legally purchased Steam installation.
- Original game content and trademarks remain the property of XGen Studios, Inc.

## StickRPG2-HD (HD textures and projector patch)

- Project: **StickRPG2-HD v1.0.3** by rebane2001
- Source: <https://github.com/rebane2001/StickRPG2-HD>
- License: The Unlicense; see [`licenses/HD-MOD-UNLICENSE.txt`](licenses/HD-MOD-UNLICENSE.txt).
- Used in v0.2.0: HD texture assets and shapes embedded in the HD xdelta patches, plus `tools/hd/projector.patch` and the projector/branding approach used by A mode.
- The HD mod's full game data, full SWFs, or original executable are not included. This project includes only patch files, the projector patch, and the installer/documentation described here.

## Adobe Flash Player 32

- Adobe Flash Player is not included in this repository or in any release ZIP.
- The installer downloads the official Flash Player 32.0.0.465 `flashplayer_32_sa.exe` from the archive below, or accepts the same file through `-FlashPlayerPath`, and verifies its SHA256.
- Download URL: <https://archive.org/download/adobe-flash-player-32.0.0.465-retail-debug/flashplayer_32_sa.exe>
- SHA256: `a4b333ac1da12026989549015303d82231982838bccfb544ba5fd188746066f0`
- B mode runs this file without modifying it. A mode applies the Unlicense projector patch to a temporary copy and creates `Stick RPG 2 HD.exe`.
- Adobe Flash Player and related trademarks are Adobe's property. Users are responsible for complying with Adobe's terms. This project is not affiliated with or endorsed by Adobe.

## xdelta3

- Tool: `xdelta3.exe`, version 3.1.0, Windows x86_64 build
- Source: <https://github.com/jmacd/xdelta-gpl/tree/v3.1.0>
- Release used: <https://github.com/jmacd/xdelta-gpl/releases/tag/v3.1.0>
- Bootstrapping zip SHA256: `b10e0d1df3e212e5a2d37d5c088d2f72ecec760bc3c26caeca51499c3118b93a`
- Bundled executable SHA256: `6855c01cf4a1662ba421e6f95370cf9afa2b3ab6c148473c63efe60d634dfb9a`
- License: GNU General Public License version 2 (xdelta3), plus Apache License 2.0 for the bundled `cpp-btree` component.

**License files:**

- [`licenses/xdelta3-GPL-2.0.txt`](licenses/xdelta3-GPL-2.0.txt)
- [`licenses/xdelta3-cpp-btree-Apache-2.0.txt`](licenses/xdelta3-cpp-btree-Apache-2.0.txt)

**Corresponding source:** [`vendor/xdelta3-v3.1.0-source.tar.gz`](vendor/xdelta3-v3.1.0-source.tar.gz) (SHA256 `40188ac0ae07d682b102c665a9c4d37cea414393eeeaf9a1d36209e87722d032`).

## Translation work

- The Traditional Chinese translation of the game's text and modified interface assets was produced for this fan project. Rights to the underlying game text and assets remain with XGen Studios.
