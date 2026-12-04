::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		::BVDemonNight.Ambush.reset();
		return __original();
	};
});
::BVDemonNight.MH.hook("scripts/entity/tactical/player", function(q) {
	q.onCombatStart = @(__original) function()
	{
		local result = __original();
		::BVDemonNight.Ambush.onPlayerCombatStart();
		return result;
	};
});
