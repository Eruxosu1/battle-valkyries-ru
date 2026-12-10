// Load order matters: config -> utilities -> systems -> settings -> hooks.
::include("bv-demon-night/config/demon_night_config.nut");
::include("bv-demon-night/config/demon_sprites.nut");
::include("bv-demon-night/systems/ai_registry.nut");
::include("bv-demon-night/systems/util.nut");
::include("bv-demon-night/systems/fx.nut");
::include("bv-demon-night/systems/probe.nut");
::include("bv-demon-night/systems/region_state.nut");
::include("bv-demon-night/systems/attack_plan.nut");
::include("bv-demon-night/systems/spawn_probe.nut");
::include("bv-demon-night/systems/demon_world.nut");
::include("bv-demon-night/systems/demon_ambush.nut");
::include("bv-demon-night/systems/knockback.nut");
::include("bv-demon-night/systems/dust_fade.nut");
::include("bv-demon-night/systems/demon_registry.nut");
::include("bv-demon-night/systems/awakening.nut");
::include("bv-demon-night/systems/evolution.nut");
::include("bv-demon-night/systems/opaque_skills.nut");
::include("bv-demon-night/systems/demon_loadout.nut");
::include("bv-demon-night/systems/demon_sprites.nut");
::include("bv-demon-night/systems/demon_stats.nut");
::include("bv-demon-night/systems/movement_recon.nut");
::include("bv-demon-night/systems/movement_pack.nut");
::include("bv-demon-night/systems/demon_damage_cap.nut");
::include("bv-demon-night/systems/movement_probe.nut");
::include("bv-demon-night/systems/damage_meter.nut");
::include("bv-demon-night/config/mod_settings.nut");
::include("bv-demon-night/hooks/world_state.nut");
::include("bv-demon-night/hooks/actor_damage.nut");
::include("bv-demon-night/hooks/tactical_ambush.nut");
::include("bv-demon-night/hooks/demon_ranged_ai.nut");
::include("bv-demon-night/hooks/training_origin.nut");
::include("bv-demon-night/hooks/fallen_probe.nut");
::include("bv-demon-night/hooks/actor_compat.nut");
::include("bv-demon-night/hooks/training_battle_menu.nut");
::BVDemonNight.Probe.runStatic();
// Milestone 2: systems/attack_spawn.nut, hooks/tactical_state.nut, hooks/tactical_entity_manager.nut
// Milestone 3: demon damage rules in hooks/actor_damage.nut
