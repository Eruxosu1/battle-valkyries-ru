this.remilia_bloody_cataclysm_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_bloody_cataclysm";
		this.m.Name = "Septet for a Dead Princess";
		this.m.Icon = "skills/remilia_princess_septet.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "Blood and death, for the princess of the dead.";
	}

	function forceConfidentMorale()
	{
		local actor = null;
		try { actor = this.getContainer().getActor(); } catch (e) {}
		if (actor == null)
		{
			return;
		}

		try { if (actor.isNull()) return; } catch (e) {}

		try
		{
			if (actor.getMoraleState() == this.Const.MoraleState.Ignore)
			{
				return;
			}
		}
		catch (e) {}

		try
		{
			actor.setMoraleState(this.Const.MoraleState.Confident);
		}
		catch (e1)
		{
			try { actor.m.MoraleState = this.Const.MoraleState.Confident; } catch (e2) {}
		}

		try { actor.setDirty(true); } catch (e3) {}
	}

	function onAdded()
	{
		this.forceConfidentMorale();
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png", text = "Maximum Action Points [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.CataclysmActionPointBonus + "[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/initiative.png", text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Math.floor((::Remilia.Config.CataclysmInitiativeMult - 1.0) * 100 + 0.5) + "%[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/regular_damage.png", text = "Take all damage [color=" + this.Const.UI.Color.PositiveValue + "]-" + ::Math.floor(::Remilia.Config.CataclysmDamageReduction * 100 + 0.5) + "%[/color]" },
			{ id = 6, type = "text", icon = "ui/icons/fatigue.png", text = "Additional reply per round [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.CataclysmFatigueRecoveryBonus + "[/color] points of fatigue" },
			{ id = 7, type = "text", icon = "ui/icons/morale.png", text = "The morale of this battle is locked at [color=" + this.Const.UI.Color.PositiveValue + "]Confident[/color]" },
			{ id = 8, type = "hint", icon = "ui/tooltips/warning.png", text = "Only triggers Remilia; triggers when health drops below 30%, or when this hit would fall below that threshold." }
		];
	}

	function onUpdate( _properties )
	{
		local phaseFloor = 0;
		try
		{
			local phase = ::Remilia.getPhase();
			if (phase >= ::Remilia.Phase.Red) phaseFloor = ::Remilia.Config.RedMoonActionPoints;
			else if (phase >= ::Remilia.Phase.New) phaseFloor = ::Remilia.Config.NewMoonActionPoints;
		}
		catch (e) {}

		if (_properties.ActionPoints < phaseFloor)
		{
			_properties.ActionPoints = phaseFloor;
		}

		_properties.ActionPoints += ::Remilia.Config.CataclysmActionPointBonus;
		_properties.InitiativeMult *= ::Remilia.Config.CataclysmInitiativeMult;
		_properties.DamageReceivedTotalMult *= (1.0 - ::Remilia.Config.CataclysmDamageReduction);
		try { _properties.FatigueRecoveryRate += ::Remilia.Config.CataclysmFatigueRecoveryBonus; } catch (eFat) {}
		try { _properties.IsAffectedByLosingHitpoints = false; } catch (e1) {}
		try { _properties.IsAffectedByDyingAllies = false; } catch (e2) {}
		try
		{
			foreach( i, v in _properties.MoraleCheckBraveryMult )
			{
				_properties.MoraleCheckBraveryMult[i] *= 1000.0;
			}
		}
		catch (e3) {}
	}

	function onTurnStart()
	{
		this.forceConfidentMorale();
	}

	function onTurnEnd()
	{
		this.forceConfidentMorale();
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
