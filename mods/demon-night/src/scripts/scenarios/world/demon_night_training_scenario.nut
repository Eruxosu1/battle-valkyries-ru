// Demon Night: training origin (scenario). Registered by hooks/training_origin.nut in the scenario manager.
// Test ground for demon skills (stage 3). Same structure as the Battle Valkyries test company origin.
this.demon_night_training_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
	m = {},

	function create()
	{
		this.m.ID = "scenario.demon_night_training";
		this.m.Name = "Тренировка демонов (Demon Night)";
		this.m.Description = "[p]Тестовая площадка для навыков демонов Demon Night. Отряд стартует обычным способом; демоны появляются ночью по расписанию мода и по запросу в тестовом сценарии.[/p]";
		this.m.Difficulty = 1;
		this.m.Order = 12;
	}

	function isValid()
	{
		return true;
	}
});
