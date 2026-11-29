// Register the Remilia origin into the new-game origin list: "The First Kindred" (Lorelei).
::Remilia.MH.hook("scripts/scenarios/scenario_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();

		local origins = [
			{ ID = "scenario.remilia_first_kindred",  Script = ::Remilia.Config.OriginScript }
		];

		foreach( o in origins )
		{
			try
			{
				if (this.getScenario(o.ID) == null)
				{
					local scenario = this.new(o.Script);

					if (scenario.isValid())
					{
						this.m.Scenarios.push(scenario);
					}
				}
			}
			catch (e)
			{
				::Remilia.log("origin register error (" + o.ID + "): " + e);
			}
		}

		try { this.m.Scenarios.sort(this.onOrderCompare); } catch (e) {}
	}
});

