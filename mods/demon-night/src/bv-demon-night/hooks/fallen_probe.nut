// Diagnostic (v0.9.31): logs every call to World.Statistics.addFallen, which runs when a brother dies.
// The next battle log will show whether the death reaches addFallen and what comes right before the
// "index 'Statistics'" error. The wrapper calls the original with the same arguments and rethrows errors.
::BVDemonNight.FallenProbe <- {
	WrappedFor = null,

	function install()
	{
		// Reading a missing key throws in Squirrel, so test for the slot first.
		local S = ("Statistics" in ::World) ? ::World.Statistics : null;
		if (S == null)
		{
			// Test battles (training scenario) have no campaign, so World.Statistics does not exist. A brother's death
			// then fails inside addFallen and the brother stays on the field with negative HP. A no-op stub keeps the
			// death valid. Campaign battles have the real object and are not touched.
			local stub = {
				function addFallen( _fallen ) { ::logInfo("[Demon Night][Fallen] stub addFallen (no campaign)"); }
				function getFlags() { return { function get( k ) { return 0; } function set( k, v ) {} function increment( k, v = 1 ) {} }; }
				function getFallen() { return []; }
			};
			::World.rawset("Statistics", stub);
			S = ::World.Statistics;
			::logInfo("[Demon Night][Fallen] World.Statistics missing (test battle): stub installed");
		}
		if (this.WrappedFor == S) return;
		local orig = S.addFallen;
		S.addFallen = function (_fallen)
		{
			::logInfo("[Demon Night][Fallen] addFallen call: arg=" + (_fallen == null ? "null" : typeof _fallen));
			try
			{
				return orig.acall([this, _fallen]);
			}
			catch (e)
			{
				::logError("[Demon Night][Fallen] addFallen threw: " + e);
				throw e;
			}
		};
		this.WrappedFor = S;
		::logInfo("[Demon Night][Fallen] addFallen wrapped");
	}
};

::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.FallenProbe.install(); } catch (e) { ::logWarning("[Demon Night][Fallen] install failed: " + e); }
		return r;
	};
});
