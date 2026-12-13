# Reproducing the findings

## Cross-map combat

The [Anomaly 1.5.3 simulator](https://github.com/Tosox/STALKER-Anomaly-gamedata/blob/6187cf7131134ca196feb3e1ecde7cded17ffb0b/gamedata/scripts/sim_offline_combat.script#L377-L456) compares positions in each level's local coordinate system. Both Full and On smarts only call the same opponent validation function.

Run [the test](../tests/offline-combat.lua) with the stock 1.5.2 or 1.5.3 script. The fixture starts 40 synthetic squads on Garbage. Two enemies start at vertices 668 and 870. The second crosses to Wild Territory at 1963. Their local X and Z coordinates then appear about 15 metres apart. The first map still has 39 eligible squads. The test counts attempted battles before damage or deaths.

| Test | Stock Full | Stock On smarts only | Expected |
| --- | ---: | ---: | ---: |
| Enemies 19 m apart on one map | 1 | 1 | 1 |
| Exactly 20 m apart with the stock distance setting | 0 | 0 | 0 |
| Distant enemies before crossing | 0 | 0 | 0 |
| After crossing, before the next scan | 1 | 1 | 0 |
| After crossing and another scan | 0 | 1 | 0 |

In the second mode, both squads remain assigned to the same smart terrain. The fixture tests the squad on the crowded map first. It demonstrates a possible selection error in the Lua code. An in-game trace is still needed to measure frequency.

## Population filter

With Warfare off, Full enabled and stalker and mutant factors of 1 and 1.5, the [population comparison](https://github.com/Tosox/STALKER-Anomaly-gamedata/blob/6187cf7131134ca196feb3e1ecde7cded17ffb0b/gamedata/scripts/sim_offline_combat.script#L311-L343) passes at 39 eligible squads. The simulator filters out some squads before counting. Its comment and implementation disagree about the direction of the comparison.

In a replay of 22 GAMMA save snapshots, the largest conservative estimate was 36 eligible squads on one map. The replay used saved task exclusions and seven known non-common Agroprom sections, treating remaining decoded squads as eligible. No map passed in these snapshots. They cannot establish what ran between saves, or how a different mod list would behave.

Before changing that rule, measure per-level counts before and after exclusions, rejected and accepted pairs, casualties, spawns and scan time. Preserve a baseline at the original settings.

## Travel between Garbage and Bar

Across 20 quicksaves, two separate squads were recorded at Garbage vertex 866. When the player entered Garbage the NPCs came online there. Both squads were at northern Bar vertex 1813 within 93 game seconds. This is an upper bound on the time of the crossing. It does not show the remaining offline distance. The nearest Duty squads in the next snapshot were about 270 metres away.

Use a checkpoint with the player outside Garbage and an offline squad at the exit. Record game time, current and next vertex, assigned destination and online status. Track a second squad as a control if one is available.

1. Stay outside Garbage for 90 game minutes. Make a separate save at 30 minutes and keep playing. Record the first crossing.
2. Reload the 30-minute save and continue under the same conditions. Compare the crossing times only if the next edge is unchanged.
3. Return to the original checkpoint and enter Garbage. Compare when the squad comes online with when it changes level.
4. Repeat with an unrelated level transition that keeps the target offline. This separates reloading the world from switching the squad online.

The [path manager](https://github.com/themrdemonized/xray-monolith/blob/6082a14506f6f5459081165dd5744d2e3b3a75c3/src/xrGame/alife_monster_detail_path_manager.cpp#L124-L198) already preserves progress when replanning along the same edge. An engine trace may be needed to see the distance counter across reloads. A stationary PDA marker alone cannot establish loss of progress.
