this.remilia_vampire_fork_skill <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "actives.remilia_vampire_fork";
		this.m.Name = "Vampire Fork";
		this.m.Description = "Awakens a brief melee vampiric instinct. In the next few rounds, the melee health damage of the offspring Kindred will restore its own health and tear the prey into supplies of Bleeding.";
		this.m.Icon = "skills/remilia_vampire_fork.png";
		this.m.IconDisabled = "skills/remilia_vampire_fork_sw.png";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.Active;
		this.m.Order = this.Const.SkillOrder.NonTargeted + 5;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = ::Remilia.Config.VampireForkAP;
		this.m.FatigueCost = ::Remilia.Config.VampireForkFatigue;
		this.m.MinRange = 0;
		this.m.MaxRange = 0;
	}

	function getLifestealPercent()
	{
		local actor = null;
		try { actor = this.getContainer().getActor(); } catch (e) {}
		return ::Math.floor(::Remilia.getKindredMeleeLifestealFraction(actor) * 100.0 + 0.5);
	}

	function isUsable()
	{
		if (!this.skill.isUsable())
		{
			return false;
		}

		local user = null;
		try { user = this.getContainer().getActor(); } catch (e) {}
		if (user == null || !::Remilia.isKindred(user) || ::Remilia.isRemiliaActor(user))
		{
			return false;
		}

		return ::Remilia.getPool() >= ::Remilia.Config.VampireForkBloodCost;
	}

	function getTooltip()
	{
		local pool = ::Remilia.getPool();
		local cost = ::Remilia.Config.VampireForkBloodCost;
		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.VampireForkAP + "[/color] Action Points" },
			{ id = 4, type = "text", icon = "ui/icons/fatigue.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.VampireForkFatigue + "[/color] Fatigue" },
			{ id = 5, type = "text", icon = "ui/icons/special.png", text = "Consumption [color=#e63946]" + cost + "[/color] blood" },
			{ id = 6, type = "text", icon = "ui/icons/health.png", text = "Melee health damage [color=" + this.Const.UI.Color.PositiveValue + "]" + this.getLifestealPercent() + "%[/color] Converts to healing, lasting [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.VampireForkTurns + "[/color] turns" },
			{ id = 7, type = "text", icon = "ui/icons/bleeding.png", text = "Applies [color= when dealing life damage" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.VampireForkBleedDamage + "[/color] points Bleeding for [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.VampireForkBleedTurns + "[/color] turns" },
			{ id = 8, type = "text", icon = "ui/icons/special.png", text = "Each time it takes effect, the spell's Kindred is reduced by [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.VampireForkHungerReliefOnHit + "[/color] A little thirsty" },
			{ id = 9, type = "text", icon = "ui/icons/special.png", text = "Only affects health damage caused by melee combat; ranged damage and armor damage do not drain blood." }
		];

		if (pool < cost)
		{
			ret.push({ id = 10, type = "text", icon = "ui/tooltips/warning.png", text = "Blood Pool Insufficient: Current [color=#e63946]" + pool + "[/color] / " + cost });
		}

		return ret;
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null || ::Remilia.isRemiliaActor(_user) || !::Remilia.isKindred(_user))
		{
			return false;
		}

		if (::Remilia.getPool() < ::Remilia.Config.VampireForkBloodCost)
		{
			return false;
		}

		::Remilia.spendPool(::Remilia.Config.VampireForkBloodCost);

		try { _user.getSkills().removeByID("effects.remilia_vampire_fork"); } catch (e) {}

		local effect = ::new(::Remilia.Config.VampireForkEffectScript);
		effect.setStats(::Remilia.Config.VampireForkTurns);
		_user.getSkills().add(effect);
		_user.getSkills().update();

		try
		{
			if (_user.isPlacedOnMap())
			{
				this.spawnIcon("status_effect_01", _user.getTile());
			}
		}
		catch (e) {}

		return true;
	}
});
