::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		::BVDemonNight.Ambush.reset();
		return __original();
	};
});
::BVDemonNight.MH.hook("scripts/entity/tactical/tactical_entity_manager", function(q) {
	q.setupEntity = @(__original) function(actor, troop)
	{
		local result = __original(actor, troop);
		::BVDemonNight.Ambush.onSetupEntity(actor, troop);
		return result;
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
