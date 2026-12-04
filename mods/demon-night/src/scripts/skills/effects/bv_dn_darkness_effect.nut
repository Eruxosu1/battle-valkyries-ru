// Demon Night: "Darkness". Hidden effect put on every company unit in a demon battle.
// Caps the unit's Vision (tiles) so the company only sees BattleVision tiles around itself.
// Runs after other skills (Order.Last) so that traits which raise Vision do not undo the cap.
this.bv_dn_darkness_effect <- this.inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "effects.bv_dn_darkness";
		this.m.Name = "Darkness";
		this.m.Description = "Demons hide in the dark. Only a few tiles around the company are visible.";
		this.m.Type = this.Const.SkillType.StatusEffect;
		if ("Last" in this.Const.SkillOrder) this.m.Order = this.Const.SkillOrder.Last;
		this.m.IsActive = false;
		this.m.IsHidden = true;
		this.m.IsSerialized = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function onUpdate( _properties )
	{
		local cap = ::BVDemonNight.Ambush.CurrentVision != null ? ::BVDemonNight.Ambush.CurrentVision : ::BVDemonNight.Config.BattleVision;
		if (_properties.Vision > cap) _properties.Vision = cap;
	}
});
