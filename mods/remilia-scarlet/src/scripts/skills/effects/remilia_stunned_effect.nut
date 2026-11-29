this.remilia_stunned_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 1
	},

	function create()
	{
		this.m.ID = "effects.stunned";
		this.m.Name = "dizziness";
		this.m.Icon = "skills/status_effect_05.png";
		this.m.IconMini = "status_effect_05_mini";
		this.m.Overlay = "status_effect_05";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "This character is knocked unconscious by the pressure of Red Moon, which lasts [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] turns, during which no action can be taken.";
	}

	function getTooltip()
	{
		return [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			}
		];
	}

	function setTurns( _t )
	{
		this.m.TurnsLeft = ::Math.max(1, _t);
		try
		{
			if (this.getContainer() != null && this.getContainer().getActor() != null)
			{
				this.m.TurnsLeft = ::Math.max(1, _t + this.getContainer().getActor().getCurrentProperties().NegativeStatusEffectDuration);
			}
		}
		catch (e)
		{
		}
	}

	function addDazed()
	{
		try
		{
			if (!this.getContainer().hasSkill("effects.dazed"))
			{
				this.getContainer().add(::new("scripts/skills/effects/dazed_effect"));
			}
		}
		catch (e)
		{
		}
	}

	function onAdded()
	{
		local actor = this.getContainer().getActor();
		local props = actor.getCurrentProperties();

		try
		{
			if (::Remilia.rollSupernaturalStunResistance(actor))
			{
				::Remilia.logSupernaturalStunResistance(actor);
				this.removeSelf();
				return;
			}
		}
		catch (e) {}

		local steel = this.getContainer().getSkillByID("perk.steel_brow");

		if (steel != null)
		{
			if (!actor.isHiddenToPlayer())
			{
				this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(actor) + "by virtue of" + steel.getName() + "Resisted the stun, but fell into a daze instead.");
			}

			this.removeSelf();
			this.addDazed();
			return;
		}

		local guard = this.getContainer().getSkillByID("effects.shieldwall");

		if (guard == null)
		{
			guard = this.getContainer().getSkillByID("effects.legend_fortify");
		}

		if (guard != null)
		{
			if (!actor.isHiddenToPlayer())
			{
				this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(actor) + "Escaped the stun, but lost" + guard.getName());
			}

			if (!props.IsImmuneToStun)
			{
				guard.removeSelf();
			}

			this.removeSelf();
			return;
		}

		local statusResisted = false;

		if (props.IsResistantToAnyStatuses && this.Math.rand(1, 100) <= 50)
		{
			statusResisted = true;
		}

		if (!statusResisted && props.IsResistantToPhysicalStatuses && this.Math.rand(1, 100) <= 33)
		{
			statusResisted = true;
		}

		local crrd = false;
		try
		{
			crrd = this.getContainer().hasSkill("perk.crrangeddefense") ? this.Math.rand(1, 100) <= actor.getBaseProperties().RangedDefense : false;
		}
		catch (e)
		{
			crrd = false;
		}

		if (statusResisted || crrd)
		{
			if (!actor.isHiddenToPlayer())
			{
				this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + "Escaped from stunning by virtue of abnormal physiological structure");
			}

			this.removeSelf();
		}
		else if (!props.IsImmuneToStun)
		{
			this.m.Container.removeByID("effects.spearwall");
			this.m.Container.removeByID("effects.riposte");
			this.m.Container.removeByID("effects.return_favor");
			this.m.Container.removeByID("effects.possessed_undead");
			this.m.Container.removeByID("effects.legend_vala_currently_chanting");
			this.m.Container.removeByID("effects.legend_vala_in_trance");
		}
		else
		{
			this.m.IsGarbage = true;
		}
	}

	function onRemoved()
	{
		local actor = this.getContainer().getActor();

		if (actor.hasSprite("status_stunned"))
		{
			actor.getSprite("status_stunned").Visible = false;
		}

		actor.setDirty(true);
	}

	function onUpdate( _properties )
	{
		local actor = this.getContainer().getActor();

		if (!actor.getCurrentProperties().IsImmuneToStun)
		{
			if (this.m.TurnsLeft != 0)
			{
				_properties.IsStunned = true;
				actor.setActionPoints(0);

				if (actor.hasSprite("status_stunned"))
				{
					actor.getSprite("status_stunned").setBrush(this.Const.Combat.StunnedBrush);
					actor.getSprite("status_stunned").Visible = true;
				}

				actor.setDirty(true);
			}
			else
			{
				if (actor.hasSprite("status_stunned"))
				{
					actor.getSprite("status_stunned").Visible = false;
				}

				actor.setDirty(true);
			}
		}
		else
		{
			this.removeSelf();
		}
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
			local actor = this.getContainer().getActor();

			if (actor.hasSprite("status_stunned"))
			{
				actor.getSprite("status_stunned").Visible = false;
			}

			actor.setDirty(true);
		}
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
