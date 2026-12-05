// Adds the Demon Night training battle to the "Выбор сценария" list (id 50) and launches it.
// Wraps the Legends main-menu hook: the original list and switch are kept, our entry is appended.
::mods_hookExactClass("states/main_menu_state", function(o) {
	local origSibling = o.onSiblingAdded;
	o.onSiblingAdded = function ( _stateName )
	{
		if (_stateName == "TacticalState" && this.m.SelectedScenarioID == 50)
		{
			local tacticalState = this.RootState.get(_stateName);
			if (tacticalState != null)
			{
				tacticalState.setScenario(this.new("scripts/scenarios/tactical/demon_night_training"));
			}
			return;
		}
		origSibling.call(this, _stateName);
	};

	local origList = o.scenario_menu_module_onQueryData;
	o.scenario_menu_module_onQueryData = function ()
	{
		local result = origList.call(this);
		if (::BVDemonNight.Config.TrainingBattleEnabled)
		{
			result.push({
				id = 50,
				name = "Тренировка демонов (Demon Night)",
				description = "[p=c]Тестовый бой: отряд против демонов Demon Night. Проверка навыков демонов и тактики.[/p]"
			});
		}
		return result;
	};
});
