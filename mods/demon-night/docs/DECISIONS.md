# Demon Night: design decisions (confirmed by the designer)

Source of truth for rules that were agreed after the design docs were written. If a value here
conflicts with SPEC.md or COMBAT_RULES.md, this file wins; update the older doc when you touch it.

## Who can kill demons
- Only Battle Valkyries managed skills and Battle Valkyries signature weapons (mod_battle_valkyries.weapon.*, grail items).
- Generic skills and weapons (Aura, Full Concentration, Second Wind, normal weapons) wound but never kill.
- Future Demon Night weapons/skills may be added to the lethal list through config (SignatureWeaponIDPrefixes).

## When demons come
- No attacks before game day 30 (AttackStartDay).
- Attacks require at least one Battle Valkyrie in the company (roster or reserve, wounded or not). No valkyrie = no attacks.
- Attacks every 2 nights in the region; every night while camped near a city; none inside a town.
- Muzan (night 15 and after): attends every attack until the company leaves the region.

## Demon strength
- Ordinary demons: HP scales with company strength ("КПД"). Weak company = lower HP.
- Lower moons, upper moons, Muzan: fixed boss HP (bosses), but abilities differ per moon.
- Difficulty ramp (HPScale): x0.6 at day 30, linear to x1.0 at day 75, x1.0 after.
- Target HP ranges (to verify in play): ordinary 2 000-3 000, lower moon 6 000-9 000, upper moon 18 000-25 000, Muzan 40 000+.
- Per-round damage caps stay as in COMBAT_RULES.md (35 / 16 / 11 / 7 %). Upper moons cannot die faster than 10 rounds.

## Shadow valkyries
- Shadows copy the player's valkyrie level and stats at spawn, and use the same skills.
- Count: 2 shadows per player valkyrie (ShadowPerValkyrie), capped (ShadowCap).

## Moons: retreat, win, lose
- Dawn is round 25: surviving the fight is a company victory; remaining demons die.
- Lower moons that are still alive at dawn die if caught. Escape is not guaranteed for them.
- Upper moons start fleeing on round 24 (MoonRetreatRound): invulnerable and escape 100 %.
  If an upper moon was not killed by round 24, the fight is a draw: it survives, grows stronger, and returns.
- Killed lower moons: Muzan picks new ones after 15 days. Killed upper moons: Muzan grows stronger, absorbs part of the power and skills of the dead moon. All upper moons dead: Muzan comes on night 7.
- Lower moons may return if they survived a previous fight (pool of 20-30 skills, combined into different moons).
- Upper moon memory (MoonMemory): on first meeting, moons only guess which valkyries are dangerous. Later meetings: the moon remembers which valkyries hurt it or used abilities against it, and prioritises them.
- Two upper moons in one attack: late game only (from day 300), chance 10-15 % (DoubleUpperChance). Otherwise one per attack.

## Open
- The exact meaning of "day 300" is assumed to be game day 300.
- Shadow copy: exact stat copy (including gear?) is not decided. Assume stats and skills only.

## Added after the second review
- Day 300 is game day 300 (confirmed).
- Shadow valkyries copy level, stats, skills, own equipment and named weapons (ShadowCopyNamedWeapons).
- Ordinary demons come in mixed squads with subgroups and ability variants. HP cap 1 500 (OrdinaryHPMax). No HP inflation with company strength. Company strength (КПД) affects squad size, composition and AI aggression, not HP.
- Evolution: when the company easily beats ordinary demons, they can evolve in battle into Nachzehrer. Their ability to feed on fallen bodies is unlocked only in battles where demons are being pushed back (EvolveWhenPushedBack).
- Moons arrive with an escort of ordinary demons.
- Attack encircles the company; no line-up against the company wall.
- Start positions: anywhere on the map at a moderate distance (SpawnRingTiles, to verify in play). Attackers must not be visible to the company on the first turn (SpawnHiddenFromPlayer).
- Demons may move fast and act with several actions, to attack and retreat rather than walk up in a crowd (design note from first review).

## Added after combat tests 0.5.x (see TACTICS.md)
- In demon battles the company sees at most 3-4 tiles (BattleVision = 4). Demons are placed out of sight (5-7 tiles) around the company as a group.
- Some demons are ranged (up to 12 tiles). They can hold position for the first 6 rounds to force the company to split; if ranged attacks are ineffective they switch to melee pressure.
- The company must find ranged demons by direction hints (trace), which pulls units away from the group; ordinary demons ambush separated units from the dark and vanish.
- Demons that are not attacking hide in the dark area (outside the company's vision) by default.
