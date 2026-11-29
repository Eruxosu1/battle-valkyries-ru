// Remilia bleed: a damage-over-time wound applied by every Remilia attack.
// Each turn it drains Hitpoints from the bleeding victim and feeds that spilled blood
// into the Blood pool of the Remilia that inflicted it. Modelled on Legends'
// confirmed bleed pattern (clone HitInfo -> actor.onDamageReceived) so the damage is
// dealt through the real engine path rather than by poking Hitpoints directly.
this.remilia_bleed_effect <- this.inherit("scripts/skills/skill", {
	m = {
		Damage = 5,
		TurnsLeft = 3,
		LastRoundApplied = 0,
		// Weak reference to the Remilia that caused the bleed (for kill credit + feeding).
		Source = null
	},

	function create()
	{
		this.m.ID = "effects.remilia_bleed";
		this.m.Name = "bloodletting";
		this.m.KilledString = "Drained of blood";
		this.m.Icon = "skills/remilia_vampire_sting.png";
		this.m.IconMini = "status_effect_01_mini";
		this.m.Overlay = "status_effect_01";
		this.m.Type = this.Const.SkillType.StatusEffect | this.Const.SkillType.DamageOverTime;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setStats( _damage, _turns )
	{
		this.m.Damage = _damage;
		this.m.TurnsLeft = _turns;
	}

	function setSource( _actor )
	{
		try { this.m.Source = ::MSU.asWeakTableRef(_actor); }
		catch (e) { this.m.Source = _actor; }
	}

	// The living Remilia that owns this bleed, or null if it is gone / off the map.
	function getSource()
	{
		if (this.m.Source == null)
		{
			return null;
		}

		try
		{
			if (::MSU.isNull(this.m.Source))
			{
				return null;
			}
		}
		catch (e)
		{
			// Not an MSU weak ref (fallback path) - fall through and validate directly.
		}

		try
		{
			if (this.m.Source.isAlive() && this.m.Source.isPlacedOnMap())
			{
				return this.m.Source;
			}
		}
		catch (e)
		{
		}

		return null;
	}

	function getName()
	{
		return this.m.Name;
	}

	function getDescription()
	{
		return "This creature is suffering from wounds caused by the blood demon Bleeding, next [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] lost every round during the round [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.Damage + "[/color] Health. The gorefiend drinks the blood that is shed.";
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

	// For kill credit: attribute the bleed death to the Remilia if it is still around,
	// otherwise fall back to the bleeding actor (matches Legends' bleed behaviour).
	function getAttacker()
	{
		local source = this.getSource();
		local self = this.getContainer().getActor();

		if (source != null && source.getID() != self.getID())
		{
			return source;
		}

		return self;
	}

	function applyDamage()
	{
		if (this.m.LastRoundApplied == this.Time.getRound())
		{
			return;
		}

		this.m.LastRoundApplied = this.Time.getRound();

		local actor = this.getContainer().getActor();
		this.spawnIcon("status_effect_01", actor.getTile());

		local attacker = this.getAttacker();
		local beforeAttackerStats = null;
		local beforeTargetStats = null;
		local beforeTargetDamageState = null;
		try { beforeAttackerStats = ::Remilia.captureCombatDamageStats(attacker); } catch (e) {}
		try { beforeTargetStats = ::Remilia.captureCombatDamageStats(actor); } catch (e) {}
		try { beforeTargetDamageState = ::Remilia.captureActorDamageState(actor); } catch (e) {}

		local hitInfo = clone this.Const.Tactical.HitInfo;
		hitInfo.DamageRegular = this.m.Damage;
		hitInfo.DamageDirect = 1.0;
		hitInfo.BodyPart = this.Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 0.0;
		actor.onDamageReceived(attacker, this, hitInfo);
		try { ::Remilia.recordCombatDamage(attacker, actor, hitInfo, beforeAttackerStats, beforeTargetStats, beforeTargetDamageState); } catch (e) {}

		// Feeding: the spilled blood flows into the coven's shared Blood pool.
		if (("Remilia" in ::getroottable()) && ("addPool" in ::Remilia))
		{
			local gain = ::Math.ceil(this.m.Damage * ::Remilia.Config.BloodPerBleedDamage);
			::Remilia.addPool(gain);
			try { ::Remilia.feedAllKindred(::Remilia.Config.HungerPerBleedingEnemyTurn); } catch (e) {}

			// Show the drain feeding back to the Remilia that caused it, if it's still around.
			local source = this.getSource();
			if (source != null)
			{
				try { source.spawnIcon("status_effect_01", source.getTile()); } catch (e) {}
			}
		}

		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}

	function onUpdate( _properties )
	{
	}

	function onTurnEnd()
	{
		this.applyDamage();
	}

	function onWaitTurn()
	{
		this.applyDamage();
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});

