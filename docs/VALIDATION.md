# 1.1.0 — stable release

Promoted from the maintainer-approved RC2 feature set on 13 December 2026. The stable package was rebuilt with version 1.1.0 in About and the setup window. Validation after that rebuild:

| Check | Result |
| --- | --- |
| Python source/tool tests | 16 passing |
| UCC mod and room compilation (Linux UT99 469e) | 0 errors, 0 warnings |
| Native training matrix | 282 checks passing |
| Native engine regression | 52 checks passing |
| Native client/UWindow regression | 50 checks passing |
| Player ZIP contents | UTAT.u, UTAT.int, included map and Spanish instructions only |
| Manual feature acceptance | Maintainer approved RC2 before stable promotion |

The automated client runs with `-nosound`; physical audio/input/visual acceptance is manual and does not certify every client/platform. No behavior changes were made between the accepted RC2 and stable release preparation; version strings and release documentation were updated. The installable ZIP SHA-256 is `4e44e9b1025d90766164e9ab6b813696632806790a5b57bad77ab60c73d62cd5`.

The release workflow publishes the already compiled ZIP and checksum after an approved merge to main. It verifies the archive and stable version, does not require a hosted UT/UCC installation, and never deploys a live game server. Existing v1.1.0 releases are left unchanged on a rerun.

# 1.1.0-rc2 — test build

UCC rebuilt the package and room on Linux UT99 469e (0 errors, 0 warnings). The source-tool suite passed all 16 tests, the native engine smoke passed 52 checks, and the expanded training matrix passed 282 checks (five exercises × four distances × three sizes, respawns, mixed route determinism, accepted/invalid/beam damage, sound throttling, off preference and unchanged accuracy). The standalone UWindow regression checks mixed exercise and hit sound across room travel, comparisons and quick repeat. The sound is an original short WAV embedded inside UTAT.u; test runs use -nosound, so actual audibility, volume and mouse feel remain manual acceptance items.

Manual acceptance: select Mixed random, watch all three movement styles, shoot with hit sound On and Off, confirm misses remain silent, then compare sensitivities and restart UT to confirm persistence. The public version remains 1.0.0.

# 1.1.0-rc1 — test build

UCC rebuilt the package and room on Linux 469e (zero warnings/errors); 16 source-tool tests passed. The native client ran 50 checks, including four A/B legs, restoration after every leg and on cancellation, paired positions and distinct second route, pooled score calculation, progress access and repeating the actual last exercise. The A/B fixture advances the game clock and supplies known counters to check the summary. It is not a physical mouse test. The normal training matrix also passed (199 assertions).

Manual acceptance: try both the Mods menu from outside the room and setup inside it. Compare two familiar sensitivity values; check the original feel after cancelling and after leg four. Inspect summary readability at your normal HUD resolution, then restart UT and check My progress. Keep the v1.0.0 release for comparison.

# Validation — standalone version 1.0.0

| Check | Result |
| --- | --- |
| Developer Python tests | 16 passing |
| UnrealScript and own room build | 0 errors, 0 warnings |
| Exercise/distance/size matrix | 48 combinations; 199 native geometry/motion/history checks |
| Aerial respawn/scoring, scaled collision and movement bounds | PASS |
| Persistent ten-entry history, beam/partial status, no duplicate finish | PASS |
| Native viewport/UWindow, selection travel and rendered history pages | 36 checks passing |
| Dedicated round/weapon regression | 52 checks passing |
| Eleven weapons × primary/secondary native client checks | 22 cases passing |
| Player ZIP | Mod, int, map and Spanish instructions only |
| Actual mouse, visual fit and Windows/macOS acceptance | Pending on tester's client |

Evidence: [target/history matrix](TRAINING_SMOKE.md), [native UI](CLIENT_SMOKE.md), [round regression](ENGINE_SMOKE.md), [arsenal](ARSENAL_SMOKE.md).

Toolchain: OldUnreal 469e Linux amd64, SDL offscreen/Mesa llvmpipe for viewport tests. Native callbacks, real weapon implementations and actual rendered history frames are exercised. Opt-in geometry fixtures advance a controlled round clock; arsenal fixtures center the muzzle and move a target near the player. They are disabled in ordinary play. These checks do not certify physical input latency, human hitboxes or exact dodge physics. Random aerial/evasive motion is a training pattern.

Projectile/trace accuracy and Pulse beam contact remain separate. History records observed fire input, settings and completion; it does not detect DPI or recommend a best sensitivity. The exporter keeps distance, size and fire style in separate cohorts and still imports older logs. Random start/layout remains a source of trial variation.

IGPlus/ping/helpers remain deferred and excluded from the active package. Original game assets/toolchain remain external and are not distributed. Version [v1.0.0](https://github.com/toastycl/Aimtrainer-UT99/releases/tag/v1.0.0) has been published by the maintainer. The uploaded ZIP SHA256 matches the verified package: `8caacd3e4e8a1edc8d3fc343e0b87a1e1091b65f43797832dd133e9e3a6741b4`. No live server deployment was performed.
