# UT99 Aimtrainer v1.1.0

Stable update for the standalone Unreal Tournament 99 practice room, created by **ToastyCL** for the whole UT99 community. The maintainer accepted the RC2 feature set on **13 December 2026**; this package was rebuilt with the stable version shown in the game.

## New training features

- **Compare sensitivities:** four timed rounds in A–B / B–A order over two paired routes. Each pair shares the starting view and timed target trajectories. Results show pooled accuracy, hits per minute and individual attempts; Pulse beam contact remains separate. Your previous sensitivity returns after each round and on cancellation. DPI is an optional manual note, and the mod does not choose a winner.
- **My progress:** review the last 64 completed timed rounds, grouped by weapon, fire style, exercise, distance, size, duration and random/paired mode. See recent attempts, average, best and range.
- **Repeat last exercise:** return to ordinary practice with your last exercise settings, including after restarting UT.
- **Mixed random:** every dummy alternates lateral movement, evasive/jump patterns and aerial trajectories. A/B comparisons retain paired routes.
- **Hit sound:** short confirmation tone on accepted target damage, enabled by default and configurable On/Off. Rapid hits are throttled; the setting persists and scoring is unchanged. The original sound is embedded in the mod.

All eleven classic weapons, primary/secondary fire, infinite ammo, target size/distance options, timed/free practice and persistent ten-round history remain available.

## Install or update

1. Download **UTAT-1.1.0.zip** from this release's Assets. GitHub's Source code archives are for development, not installation.
2. Close UT and extract the ZIP into your **UT99 469e** installation, preserving folders.
3. Replace `System/UTAT.u`, `System/UTAT.int` and `Maps/DM-UTAT-Room.unr`. **Keep your ini files** to preserve settings and history.
4. Open UT normally, then **Mods → UT99 Aimtrainer**.

No Python, IGPlus, compiler, launcher, external sound file or helper is required to play. The ZIP includes Spanish installation instructions. Version 1.0.0 remains available for rollback.

Quick check: **Shock Rifle → Mixed random → Mixed distance → Normal → 30 seconds → Hit sound On**. Try a round, return with a fresh primary fire, then open **My progress** or **Compare sensitivities**.

## Validation and scope

The stable build passed 16 Python source/tool tests, UCC package/map compilation with zero errors and warnings, 282 native training checks, 52 engine checks and 50 native client/UWindow checks. The maintainer approved the RC2 feature set before promotion. Automated client tests use `-nosound`; human audio, mouse and visual acceptance comes from manual testing.

Movement patterns are training trajectories, not full enemy AI or exact player dodge physics. A/B matches target routes, but weapon spread, player movement and target eliminations can still affect results. The mod does not detect/switch DPI, measure hardware latency or simulate network ping. Original UT game assets are not distributed; no source license has been selected.

For feedback, include UT version, OS, weapon/fire mode, exercise settings and reproduction steps. See [Validation](https://github.com/toastycl/Aimtrainer-UT99/blob/v1.1.0/docs/VALIDATION.md) and the [Spanish guide](https://github.com/toastycl/Aimtrainer-UT99/blob/v1.1.0/docs/QUICKSTART_ES.md).
