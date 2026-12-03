// Load order matters: config first, then systems, then hooks.
::include("bv-demon-night/config/demon_night_config.nut");
// TODO (milestone 1): systems/region_state.nut, systems/attack_schedule.nut, hooks/world_state.nut
// TODO (milestone 2): systems/attack_spawn.nut, hooks/tactical_state.nut, hooks/tactical_entity_manager.nut
