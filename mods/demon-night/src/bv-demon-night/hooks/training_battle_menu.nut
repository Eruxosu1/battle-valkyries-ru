// Adds the Demon Night training battles to the "Выбор сценария" list and launches them.
//   50        - the old mixed pack (random demons);
//   51..55    - one wild demon of a family (Плотоядные, Они, Гротескные, Окоморфы, Флориды);
//   56..70    - clan 01..15, stage I (обычный);
//   71..85    - clan 01..15, stage II (пробуждённый);
//   86..99    - clan 01..14, stage III (эволюционный).
// The chosen demon is stored in ::BVDemonNight.TrainingSpec and read by the training scenario.
// Wraps the Legends main-menu hook: the original list and switch are kept, our entries are appended.
::BVDemonNight.TrainingMenu <- {
	WildFamilies = [ "carnivore", "oni", "grotesque", "ocular", "florid" ],

	// Spec of a menu id, or null for ids that are not ours. 50 gives { Mixed = true }.
	function specOf( _id )
	{
		if (_id == 50) return { Mixed = true };
		if (_id >= 51 && _id <= 55) return { Family = this.WildFamilies[_id - 51], Clan = null, Stage = "I" };
		// Clan entries live in 56..99 (the range the game already accepts for our menu entries): stage I = 56..70,
		// stage II = 71..85, stage III = 86..99 (clans 01..14; clan 15 has no stage III entry).
		local idx = _id - 56;
		if (idx >= 0 && idx < 44)
		{
			local stageIdx = idx / 15;
			local n = (idx % 15) + 1;
			local clan = n < 10 ? ("0" + n) : ("" + n);
			if (!(clan in ::BVDemonNight.Registry.Clans)) return null;
			return { Family = ::BVDemonNight.Registry.Clans[clan].Family, Clan = clan, Stage = stageIdx == 0 ? "I" : (stageIdx == 1 ? "II" : "III") };
		}
		return null;
	},

	function entries()
	{
		local R = ::BVDemonNight.Registry;
		local list = [];
		list.push({ id = 50, name = "Тренировка демонов: смешанный отряд", description = "[p=c]Тестовый бой: отряд против случайных демонов Demon Night.[/p]" });
		for (local i = 0; i < 5; i++)
		{
			local fam = this.WildFamilies[i];
			list.push({ id = 51 + i, name = "Дикий демон: " + R.Families[fam].Name, description = "[p=c]Тестовый бой против диких демонов семейства «" + R.Families[fam].Name + "» (навыки семьи, уровень I).[/p]" });
		}
		local stages = [ [ 0, "обычный (I)" ], [ 15, "пробуждённый (II)" ], [ 30, "эволюционный (III)" ] ];
		foreach (st in stages)
		{
			for (local n = 1; n <= 15; n++)
			{
				local clan = n < 10 ? ("0" + n) : ("" + n);
				if (!(clan in R.Clans)) continue;
				if (st[0] + n - 1 + 56 > 99) continue;
				list.push({ id = 56 + st[0] + (n - 1), name = "Клан " + clan + " " + R.Clans[clan].Name + " - " + st[1], description = "[p=c]Тестовый бой против демонов клана " + clan + " «" + R.Clans[clan].Name + "», " + st[1] + ". Семья: " + R.Families[R.Clans[clan].Family].Name + ".[/p]" });
			}
		}
		return list;
	}
};
::BVDemonNight.TrainingSpec <- null;

::mods_hookExactClass("states/main_menu_state", function(o) {
	local origSibling = o.onSiblingAdded;
	o.onSiblingAdded = function ( _stateName )
	{
		local selId = null;
		try { selId = this.m.SelectedScenarioID; } catch (e) { selId = "?"; }
		::logInfo("[Demon Night][Menu] sibling " + _stateName + " selected=" + selId);
		local spec = (_stateName == "TacticalState") ? ::BVDemonNight.TrainingMenu.specOf(this.m.SelectedScenarioID) : null;
		if (_stateName == "TacticalState") ::logInfo("[Demon Night][Menu] spec for " + selId + " = " + (spec == null ? "null" : (spec.Clan != null ? "clan " + spec.Clan : "wild")));
		if (spec != null)
		{
			local tacticalState = this.RootState.get(_stateName);
			if (tacticalState != null)
			{
				::BVDemonNight.TrainingSpec = ("Mixed" in spec) ? null : spec;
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
			foreach (e in ::BVDemonNight.TrainingMenu.entries()) result.push(e);
		}
		return result;
	};
});
