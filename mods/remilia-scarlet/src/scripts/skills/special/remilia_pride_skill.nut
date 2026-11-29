this.remilia_pride_skill <- this.inherit("scripts/skills/skill", {
	m = {
		CounterSkillCounter = 0
	},

	function create()
	{
		this.m.ID = "special.remilia_pride_skill";
		this.m.Name = "Pride of the Night King";
		this.m.Icon = "skills/remilia_pride.png";
		this.m.Description = "She allowed Fan Tie to be a sideshow, but she would not allow the blood of fate to be attached to the weapon. New Moon and Red MoonBlood Art will only respond when no main or off-hand items are equipped.";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.First + 1;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsSerialized = true;
		this.m.IsHidden = false;
	}

	function getTooltip()
	{
		local actor = this.getContainer().getActor();
		local active = ::Remilia.isPrideActive(actor);
		local color = active ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue;
		local mainhand = ::Remilia.getEquippedItem(actor, this.Const.ItemSlot.Mainhand);
		local offhand = ::Remilia.getEquippedItem(actor, this.Const.ItemSlot.Offhand);
		local mainText = mainhand == null ? "null" : "Equipped";
		local offText = offhand == null ? "null" : "Equipped";

		local ret = [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 10,
				type = "text",
				icon = "ui/icons/equipment.png",
				text = "Main hand: [color=" + color + "]" + mainText + "[/color], Deputy: [color=" + color + "]" + offText + "[/color]"
			}
		];

		if (active)
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "New Moon and Red MoonBlood Art are available; RemiliaBlood Art can suck blood."
			});
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/icons/melee_skill.png",
				text = "When an adjacent unit's melee attack Remilia misses, Remilia will counterattack once Crimson Strike without consumption or fatigue."
			});
		}
		else
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = "When holding main or off-hand items, New Moon/Red MoonBlood Art and RemiliaBlood Art lifesteal are blocked. Young MoonBlood Art, Blood Bag and Grant Blood can still be used."
			});
		}

		return ret;
	}

	function canPrideCounter( _attacker, _skill )
	{
		if (_skill == null || !this.isValidCounterEntity(_attacker))
		{
			return false;
		}

		local actor = this.getContainer().getActor();
		if (!this.isValidCounterEntity(actor))
		{
			return false;
		}

		try
		{
			if (_attacker.getID() == actor.getID())
			{
				return false;
			}
		}
		catch (e) {}

		if (!::Remilia.isPrideActive(actor))
		{
			return false;
		}

		try
		{
			if (!_skill.isAttack() || _skill.isRanged())
			{
				return false;
			}
		}
		catch (e)
		{
			return false;
		}

		try
		{
			if (actor.getTile().getDistanceTo(_attacker.getTile()) > 1)
			{
				return false;
			}
		}
		catch (e)
		{
			return false;
		}

		return true;
	}

	function isValidCounterEntity( _entity )
	{
		if (_entity == null)
		{
			return false;
		}

		try
		{
			return _entity.isAlive() && !_entity.isDying() && _entity.isPlacedOnMap();
		}
		catch (e)
		{
			return false;
		}
	}

	function onMissed( _attacker, _skill )
	{
		if (!this.canPrideCounter(_attacker, _skill))
		{
			return;
		}

		if (this.m.CounterSkillCounter == ::Const.SkillCounter)
		{
			return;
		}

		this.m.CounterSkillCounter = ::Const.SkillCounter;
		local info = {
			User = this.getContainer().getActor(),
			Target = _attacker
		};
		::Time.scheduleEvent(::TimeUnit.Virtual, ::Const.Combat.RiposteDelay, this.onPrideCounter.bindenv(this), info);
	}

	function onPrideCounter( _info )
	{
		if (_info == null || _info.User == null || _info.Target == null)
		{
			return;
		}

		local actor = _info.User;
		local target = _info.Target;
		if (!this.isValidCounterEntity(actor) || !this.isValidCounterEntity(target))
		{
			return;
		}

		if (!::Remilia.isPrideActive(actor))
		{
			return;
		}

		try
		{
			if (actor.getTile().getDistanceTo(target.getTile()) > 1)
			{
				return;
			}
		}
		catch (e)
		{
			return;
		}

		if (!actor.getSkills().hasSkill("actives.remilia_VampireSting"))
		{
			::Remilia.addArtIfMissing(actor, "VampireSting");
		}

		local art = actor.getSkills().getSkillByID("actives.remilia_VampireSting");
		if (art == null)
		{
			return;
		}

		local spec = ::Remilia.Config.Arts.VampireSting;
		local dmg = ::Math.floor(art.rollDamage(actor, spec, 0));
		if (dmg <= 0)
		{
			return;
		}

		::Remilia.dealArtDamage(actor, target, dmg, art);

		if (this.isValidCounterEntity(target))
		{
			::Remilia.applyCustomBleed(target, actor, ::Remilia.computeArtEffectValue(actor, ::Remilia.Config.VampireStingBleedDamage, "VampireSting"), ::Remilia.Config.VampireStingBleedTurns);
		}
	}
});
