// Blood Bag effect: attached to a husk raised by the Blood Bag skill. The husk fights for you as
// a normal raised thrall and bleeds a fixed amount of blood into the coven's shared pool once per
// round. Removed when the husk dies or the battle ends.
this.remilia_blood_bag_effect <- this.inherit("scripts/skills/skill", {
	m = {
		BloodPerTurn = 10,
		LastRoundApplied = 0
	},

	function create()
	{
		this.m.ID = "effects.remilia_blood_bag";
		this.m.Name = "Blood Bag";
		this.m.Icon = "skills/remilia_blood_bag.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setBloodPerTurn( _amount )
	{
		this.m.BloodPerTurn = _amount;
	}

	function getName()
	{
		return this.m.Name;
	}

	function getDescription()
	{
		return "A withered body bound by the Vampires. It fights for you and oozes towards Blood Pool at the start of each of its turns [color=" + this.Const.UI.Color.PositiveValue + "]" + this.m.BloodPerTurn + "[/color] blood.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() }
		];
	}

	function feed()
	{
		if (this.m.LastRoundApplied == this.Time.getRound())
		{
			return;
		}
		this.m.LastRoundApplied = this.Time.getRound();

		local actor = this.getContainer().getActor();
		try { this.spawnIcon("status_effect_01", actor.getTile()); } catch (e) {}

		if (("Remilia" in ::getroottable()) && ("addPool" in ::Remilia))
		{
			::Remilia.addPool(this.m.BloodPerTurn);
		}
	}

	function onTurnStart()
	{
		this.feed();
	}

	function onWaitTurn()
	{
		this.feed();
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});

