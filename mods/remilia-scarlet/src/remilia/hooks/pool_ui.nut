// Squirrel side of the on-screen Coven Blood counter. Adds a method to the tactical top-bar
// options module that the injected JS (ui/mods/remilia/remilia_pool_counter.js) polls
// via SQ.call to read the current shared pool value.

::Remilia.MH.hook("scripts/ui/screens/tactical/modules/topbar/tactical_screen_topbar_options", function(q) {
	// Returns a complete tactical readout. Blood Pool is spendable; Blood Tide is lifetime gain
	// in this battle and drives Remilia's phase thresholds.
	q.remilia_getPoolText <- function()
	{
		try
		{
			local tide = 0;
			try { tide = ::Remilia.getLifetimeBlood(); } catch (e2) {}
			// 血池上限与「血潮」之间留 3 个空格。JS 侧的 white-space 必须是 pre，
			// 否则 HTML 会把连续空格压成一个，两段会挤成「1000血潮 0」。
			return "Blood Pool" + ::Remilia.getPool() + " / " + ::Remilia.getPoolMax() + "Blood Tide" + tide;
		}
		catch (e)
		{
			return "";
		}
	}
});

::Remilia.log("pool UI hook installed");

