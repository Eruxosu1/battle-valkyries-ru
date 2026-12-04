// Registers the Demon Night training origin in the scenario list (same pattern as Battle Valkyries test origin).
::BVDemonNight.MH.hook("scripts/scenarios/scenario_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();
		if (!::BVDemonNight.Config.TrainingScenarioEnabled) return;
		if (this.getScenario("scenario.demon_night_training") != null) { ::logInfo("[Demon Night][Training] already in list"); return; }
		local scenario = this.new("scripts/scenarios/world/demon_night_training_scenario");
		if (scenario.isValid())
		{
			this.m.Scenarios.push(scenario);
			this.m.Scenarios.sort(this.onOrderCompare);
			::logInfo("[Demon Night][Training] scenario registered, list size=" + this.m.Scenarios.len());
		}
	};
});
