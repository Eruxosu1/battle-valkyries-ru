// Blood Bag: consume a nearby corpse and raise a fixed weak thrall on your side. This deliberately
// ignores the vanilla/Legends "resurrectable corpse" flag so orcs and modded enemies can be used.
this.remilia_blood_bag_skill <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "actives.remilia_blood_bag";
		this.m.Name = "Blood Bag";
		this.m.Description = "Raise temporary Blood Bag from a nearby corpse. It fights for you, oozing blood into Blood Pool each turn, and disappears when the battle is over. Can consume any spawned corpse.";
		this.m.Icon = "skills/remilia_blood_bag.png";
		this.m.IconDisabled = "skills/remilia_blood_bag_sw.png";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.Active;
		this.m.Order = this.Const.SkillOrder.First + 103;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = false;
		this.m.IsUsingHitchance = false;
		this.m.IsTargeted = true;
		this.m.IsTargetingActor = false;
		this.m.IsVisibleTileNeeded = false;
		this.m.IsStacking = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = ::Remilia.Config.BloodBagAP;
		this.m.FatigueCost = ::Remilia.Config.BloodBagFatigue;
		this.m.MinRange = 1;
		this.m.MaxRange = ::Remilia.Config.BloodBagRange;
	}

	function hasUsableCorpseOnTile( _tile )
	{
		if (_tile == null || !_tile.IsEmpty)
		{
			return false;
		}

		if (!_tile.IsCorpseSpawned || !_tile.Properties.has("Corpse"))
		{
			return false;
		}

		return true;
	}

	function canPayHitpointCost( _actor )
	{
		if (_actor == null)
		{
			return false;
		}

		try
		{
			return _actor.getHitpoints() > ::Remilia.Config.BloodBagHitpointCost;
		}
		catch (e) {}

		return false;
	}

	function isUsable()
	{
		if (!this.skill.isUsable())
		{
			return false;
		}

		local user = this.getContainer().getActor();
		if (::Remilia.isBloodBagActor(user))
		{
			return false;
		}

		return this.canPayHitpointCost(user);
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodBagAP + "[/color] Action Points" },
			{ id = 4, type = "text", icon = "ui/icons/fatigue.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodBagFatigue + "[/color] Fatigue" },
			{ id = 5, type = "text", icon = "ui/icons/health.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodBagHitpointCost + "[/color] health; health below [color=" + this.Const.UI.Color.NegativeValue + "]" + (::Remilia.Config.BloodBagHitpointCost + 1) + "Not available when [/color]" },
			{ id = 6, type = "text", icon = "ui/icons/special.png", text = "Oozing toward Blood Pool every turn [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.BloodBagPerTurn + "[/color] blood" }
		];
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
		{
			return false;
		}

		return this.hasUsableCorpseOnTile(_targetTile);
	}

	function removeCorpseFromTile( _tile )
	{
		try { this.Tactical.Entities.removeCorpse(_tile); } catch (e) {}
		try { _tile.clear(this.Const.Tactical.DetailFlag.Corpse); } catch (e) {}
		try { _tile.Properties.remove("Corpse"); } catch (e) {}
		try { _tile.Properties.remove("IsSpawningFlies"); } catch (e) {}
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null || ::Remilia.isBloodBagActor(_user) || !this.canPayHitpointCost(_user) || !this.hasUsableCorpseOnTile(_targetTile))
		{
			return false;
		}

		local faction = _user.getFaction();
		if (faction == this.Const.Faction.Player)
		{
			faction = this.Const.Faction.PlayerAnimals;
		}

		this.removeCorpseFromTile(_targetTile);

		local husk = null;
		local script = ("BloodBagThrallScript" in ::Remilia.Config) ? ::Remilia.Config.BloodBagThrallScript : "scripts/entity/tactical/enemies/zombie";
		try { husk = this.Tactical.spawnEntity(script, _targetTile.Coords.X, _targetTile.Coords.Y); }
		catch (e) { ::Remilia.log("blood bag spawn error: " + e); return false; }

		if (husk == null)
		{
			return false;
		}

		try { husk.setFaction(faction); } catch (e) {}
		try { husk.setName("Blood Bag"); } catch (e) {}
		try { husk.assignRandomEquipment(); } catch (e) {}
		try { husk.m.IsSummoned = true; } catch (e) {}
		try { husk.riseFromGround(); } catch (e) {}

		// Attach the blood-bag effect: marks the summon and feeds the pool each turn.
		try
		{
			local effect = ::new(::Remilia.Config.BloodBagEffectScript);
			effect.setBloodPerTurn(::Remilia.Config.BloodBagPerTurn);
			husk.getSkills().add(effect);
			husk.getSkills().update();
		}
		catch (e)
		{
			::Remilia.log("blood bag effect error: " + e);
		}

		try
		{
			_user.setHitpoints(::Math.max(1, _user.getHitpoints() - ::Remilia.Config.BloodBagHitpointCost));
		}
		catch (e) {}

		if (_targetTile.IsVisibleForPlayer)
		{
			try { this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(_user) + "evokes a Blood Bag"); } catch (e) {}
		}

		return true;
	}
});

