// Embrace: a Kindred turns an adjacent friendly brother into a lesser Kindred (rank = sire's rank
// + 1). A utility active - it targets an ally (unlike the damaging Blood Arts, which reject allies),
// so it inherits the plain skill base rather than the Blood Art base. Costs AP + Fatigue and spends
// blood from the coven pool (paying any shortfall from the caster's Hitpoints). All the rank / sire
// -limit / lineage rules live in ::Remilia.turnIntoKindred / canSire (kindred.nut).
this.remilia_embrace_skill <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "actives.remilia_embrace";
		this.m.Name = "Give blood";
		this.m.Description = "Give blood to your companions and transform them into low-level Kindred. Kindred will be hungry, thirsty, and blood-crazed, but its pain and death will not drag down Remilia.";
		this.m.Icon = "skills/remilia_embrace.png";
		this.m.IconDisabled = "skills/remilia_embrace_sw.png";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.Active;
		this.m.Order = this.Const.SkillOrder.First + 110;
		this.m.IsActive = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsVisibleTileNeeded = false;
		this.m.IsSerialized = false;
		this.m.ActionPointCost = ::Remilia.Config.EmbraceAP;
		this.m.FatigueCost = ::Remilia.Config.EmbraceFatigue;

		// Aim at an adjacent actor (a friendly brother).
		this.m.IsTargeted = true;
		this.m.IsTargetingActor = true;
		this.m.IsAOE = false;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
	}

	function isUsable()
	{
		if (!this.skill.isUsable())
		{
			return false;
		}

		local user = this.getContainer().getActor();
		if (!::Remilia.isKindred(user))
		{
			return false;
		}

		return true;
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
		{
			return false;
		}

		if (!_targetTile.IsOccupiedByActor)
		{
			return false;
		}

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();

		// Only your own kin: a living, allied brother (not an enemy, not the caster).
		if (target == null || target.getID() == user.getID() || !target.isAlliedWith(user))
		{
			return false;
		}

		return ::Remilia.canSire(user, target).ok;
	}

	function getTooltip()
	{
		local user = this.getContainer().getActor();
		local sired = ::Remilia.countSiredBy(user);
		local maxSired = ::Remilia.getKindredMaxSired(user);
		local childRank = ::Remilia.getKindredRank(user) + 1;

		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.EmbraceAP + "[/color] Action Points" },
			{ id = 4, type = "text", icon = "ui/icons/fatigue.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.EmbraceFatigue + "[/color] Fatigue" },
			{ id = 5, type = "text", icon = "ui/icons/special.png", text = "Consumption [color=#e63946]" + ::Remilia.Config.EmbraceBloodCost + "[/color] Blood (the shortfall is paid by health points)" },
			{ id = 6, type = "text", icon = "ui/icons/special.png", text = "Convert target to [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.getKindredRankName(childRank) + "[/color]" },
			{ id = 7, type = "text", icon = "ui/icons/special.png", text = "Converted: [color=" + this.Const.UI.Color.PositiveValue + "]" + sired + " / " + maxSired + "[/color]" }
		];

		return ret;
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null || _targetTile == null || !_targetTile.IsOccupiedByActor)
		{
			return false;
		}

		local target = _targetTile.getEntity();
		if (target == null || target.getID() == _user.getID() || !target.isAlliedWith(_user))
		{
			return false;
		}
		if (!::Remilia.canSire(_user, target).ok)
		{
			return false;
		}

		// Pay the blood price, then turn. (Verified above, so the turn should succeed.)
		::Remilia.payBloodCost(_user, ::Remilia.Config.EmbraceBloodCost, ::Remilia.Config.EmbraceBloodCost);

		if (_user.isPlacedOnMap())
		{
			this.spawnIcon("status_effect_01", _user.getTile());
		}
		if (target.isPlacedOnMap())
		{
			this.spawnIcon("status_effect_01", target.getTile());
		}

		return ::Remilia.turnIntoKindred(_user, target);
	}
});

