// 把两个新起源注册进新游戏的起源列表。
//
// 大小姐的「红雾异变」由 remilia/hooks/origin_register.nut 自己注册，这里只管新增的两个。
// Modern Hooks 的 @(__original) 是包装语义，两边各自 hook scenario_manager.create 会链式执行，
// 互不覆盖。
::Flandre.MH.hook("scripts/scenarios/scenario_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();

		local origins = [
			{ ID = "scenario.scarlet_sisters",      Script = "scripts/scenarios/world/scarlet_sisters_scenario" },
			{ ID = "scenario.flandre_devil_sister", Script = "scripts/scenarios/world/flandre_origin_scenario" }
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
						::Flandre.log("origin registered: " + o.ID);
					}
				}
			}
			catch (e)
			{
				::Flandre.log("origin register error (" + o.ID + "): " + e);
			}
		}

		try { this.m.Scenarios.sort(this.onOrderCompare); } catch (e) {}
	}
});

::Flandre.log("origin register hook installed");
