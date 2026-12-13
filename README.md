# Anomaly A-Life Fixes

A shared investigation of offline combat and squad travel in S.T.A.L.K.E.R. Anomaly and GAMMA. The repository currently contains regression tests and research notes. There is no installable addon yet.

## Start here

- [Open issues](https://github.com/vvsotnikov/anomaly-alife-fixes/issues) track findings across projects. Each issue records the evidence, the code that may need changing, and a way to verify the result.
- [Reproduction notes](docs/reproduction.md) explain the cross-map encounter, the population filter and the Garbage to Bar movement test.
- [The Lua test](tests/offline-combat.lua) runs outside the game with an unpacked copy of Anomaly's combat script.

## Work in progress

| Milestone | First question |
| --- | --- |
| [Offline combat correctness](https://github.com/vvsotnikov/anomaly-alife-fixes/milestone/1) | Can we [prevent cross-map encounters](https://github.com/vvsotnikov/anomaly-alife-fixes/issues/1) while preserving nearby encounters on the same level? |
| [Travel continuity](https://github.com/vvsotnikov/anomaly-alife-fixes/milestone/2) | Does progress survive reloading a save and bringing a squad online? |
| [Artifact quest playtests](https://github.com/vvsotnikov/anomaly-alife-fixes/milestone/3) | Can the player accept the task and keep tracking its carrier after changing maps? |

Keep [gameplay proposals](https://github.com/vvsotnikov/anomaly-alife-fixes/labels/design) separate from fixes with a known expected result. The first combat change should leave the population threshold and encounter distance alone.

## Run the test

From the repository root, use Lua 5.1 or LuaJIT with a trusted local copy of the game script. The harness executes that file with simulated engine interfaces. It counts calls to the battle function and does not open saves.

```sh
luajit tests/offline-combat.lua path/to/sim_offline_combat.script
```

The stock 1.5.2 and 1.5.3 scripts reproduce three cross-map failures out of ten checks. The command exits with status 1 when a check fails. The population measurements printed separately characterize the existing rules. They do not set a target for game balance.

## Where changes belong

| Project | Scope |
| --- | --- |
| This repository | Shared tests, diagnostics and portable Lua fixes that can be installed as an addon |
| [X-Ray Monolith](https://github.com/themrdemonized/xray-monolith) | Engine movement, path progress, online and offline transitions |
| [GAMMA](https://github.com/Grokitach/Stalker_GAMMA) | Pack-specific population policy, compatibility and cleanup scripts |
| [Serious Tasks QoL](https://github.com/Bence7661/Serious_Tasks_QoL_Pack) | Task acceptance and carrier selection |

Keep one issue here per independently testable problem. When a change belongs upstream, use a short-lived branch in a fork and link the upstream discussion or patch here. Keep playtest results together with the original report. The [unpacked Anomaly data](https://github.com/Tosox/STALKER-Anomaly-gamedata) is a reference for version comparisons.

## Reporting a problem

Include the game and engine versions, game mode, relevant settings, steps and expected result. Distinguish an in-game observation from an isolated script test or a proposed change to gameplay. Share only short, sanitized excerpts. Keep saves, personal logs and unpacked game files local.
