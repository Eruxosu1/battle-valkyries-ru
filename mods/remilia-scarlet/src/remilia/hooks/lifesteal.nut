// Lifesteal: Remilia steals life only through her Blood Arts while Night King's Pride is active.
// Lesser Kindred keep degraded melee-only lifesteal only while Vampire Fork is active. Blood is
// NOT gained here - it comes from bleed ticks (see scripts/skills/effects/remilia_bleed_effect.nut).

::Remilia.actorHasTrait <- function( _actor, _traitID )
{
	if (_actor == null)
	{
		return false;
	}

	try
	{
		return _actor.getSkills().hasSkill(_traitID);
	}
	catch (e)
	{
		return false;
	}
};

// Blood Art lifesteal fraction. Normal attacks never use this path.
::Remilia.getBloodArtLifestealFraction <- function( _attacker )
{
	local c = ::Remilia.Config;
	local frac = c.LifestealArtBase;
	if (frac < c.LifestealArtMin) frac = c.LifestealArtMin;
	// 七重奏期间翻倍（判定条件不变，仍然只看空手）
	try { frac = frac * ::Remilia.getArtLifestealMult(_attacker); } catch (e) {}
	return frac;
};

::Remilia.getKindredMeleeLifestealFraction <- function( _attacker )
{
	local rank = ::Remilia.getKindredRank(_attacker);
	local c = ::Remilia.Config;
	local steps = rank - 2;
	if (steps < 0) steps = 0;
	local frac = c.LifestealMeleeBase - c.LifestealMeleePerRank * steps;
	return frac < c.LifestealMeleeMin ? c.LifestealMeleeMin : frac;
};

::Remilia.hasVampireForkEffect <- function( _actor )
{
	if (_actor == null)
	{
		return false;
	}

	try
	{
		return _actor.getSkills().hasSkill("effects.remilia_vampire_fork");
	}
	catch (e)
	{
		return false;
	}
};

::Remilia.canUseKindredMeleeLifesteal <- function( _actor, _skill )
{
	return _actor != null
		&& ::Remilia.isKindred(_actor)
		&& !::Remilia.isRemiliaActor(_actor)
		&& ::Remilia.hasVampireForkEffect(_actor)
		&& ::Remilia.isMeleeLifestealSkill(_skill);
};

::Remilia.MH.hook("scripts/entity/tactical/actor", function(q) {
	// this = the entity taking damage; _attacker = the entity dealing it.
	q.onDamageReceived = @(__original) function( _attacker, _skill, _hitInfo )
	{
		try
		{
			if (_attacker != null && ::Remilia.isRemiliaActor(_attacker)
				&& this.getSkills().hasSkill("effects.remilia_blood_mark"))
			{
				_hitInfo.DamageDirect = 1.0;
			}
		}
		catch (e) {}

		try
		{
			::Remilia.applyCataclysmPreDamage(this, _hitInfo);
		}
		catch (e) {}

		local ret = __original(_attacker, _skill, _hitInfo);

		try
		{
			if (_attacker == null || !_attacker.isAlive())
			{
				return ret;
			}

			if (!::Remilia.actorHasTrait(_attacker, ::Remilia.Config.TraitID))
			{
				return ret;
			}

			// Skip our own bleed ticks: those feed Blood on their own and must not also
			// grant lifesteal (that would double-dip off a single wound).
			try
			{
				if (_skill != null && _skill.getID() == "effects.remilia_bleed")
				{
					return ret;
				}
			}
			catch (e)
			{
			}

			local hpDamage = 0;
			try { hpDamage = _hitInfo.DamageInflictedHitpoints; } catch (e) { hpDamage = 0; }

			if (hpDamage <= 0)
			{
				return ret;
			}

			local frac = 0.0;
			local isVampireForkHit = false;
			if (::Remilia.isRemiliaActor(_attacker))
			{
				if (!::Remilia.canUseRemiliaArtLifesteal(_attacker, _skill))
				{
					return ret;
				}

				frac = ::Remilia.getBloodArtLifestealFraction(_attacker);
			}
			else
			{
				if (!::Remilia.canUseKindredMeleeLifesteal(_attacker, _skill))
				{
					return ret;
				}

				isVampireForkHit = true;
				frac = ::Remilia.getKindredMeleeLifestealFraction(_attacker);
			}

			local heal = ::Math.ceil(hpDamage * frac);

			if (heal > 0)
			{
				local newHP = ::Math.min(_attacker.getHitpointsMax(), _attacker.getHitpoints() + heal);
				_attacker.setHitpoints(newHP);
			}

			if (isVampireForkHit)
			{
				try { ::Remilia.feedKindred(_attacker, ::Remilia.Config.VampireForkHungerReliefOnHit); } catch (fe) {}
				try
				{
					if (this != null && this.isAlive())
					{
						::Remilia.applyCustomBleed(this, _attacker, ::Remilia.Config.VampireForkBleedDamage, ::Remilia.Config.VampireForkBleedTurns);
					}
				}
				catch (be) {}
			}
		}
		catch (e)
		{
			::Remilia.log("lifesteal error: " + e);
		}

		return ret;
	}
});

