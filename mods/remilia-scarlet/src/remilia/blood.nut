// Blood resource API. Blood is stored on each actor as a flag, so it serializes with the save
// automatically (no custom save/load handling needed).

::Remilia.BloodFlag <- "remilia.blood";

::Remilia.getBlood <- function( _actor )
{
	if (_actor == null)
	{
		return 0;
	}

	try
	{
		return _actor.getFlags().getAsInt(::Remilia.BloodFlag);
	}
	catch (e)
	{
		return 0;
	}
};

::Remilia.setBlood <- function( _actor, _value )
{
	if (_actor == null)
	{
		return;
	}

	local v = _value;
	if (v < 0) v = 0;
	if (v > ::Remilia.Config.BloodMax) v = ::Remilia.Config.BloodMax;

	try
	{
		_actor.getFlags().set(::Remilia.BloodFlag, v);
	}
	catch (e)
	{
	}
};

::Remilia.addBlood <- function( _actor, _delta )
{
	::Remilia.setBlood(_actor, ::Remilia.getBlood(_actor) + _delta);
};

// Give a newly-turned Remilia its starting blood.
::Remilia.initBlood <- function( _actor )
{
	::Remilia.setBlood(_actor, ::Remilia.Config.BloodStart);
};

// Apply (or refresh) the Remilia bleed on a victim, crediting _source as the Remilia
// that caused it. Refreshing resets the bleed to full duration.
::Remilia.applyBleed <- function( _victim, _source )
{
	if (_victim == null || _source == null)
	{
		return;
	}

	try
	{
		local skills = _victim.getSkills();
		local id = "effects.remilia_bleed";

		if (skills.hasSkill(id))
		{
			local effect = skills.getSkillByID(id);
			effect.setStats(::Remilia.Config.BleedDamage, ::Remilia.Config.BleedTurns);
			effect.setSource(_source);
		}
		else
		{
			local effect = ::new(::Remilia.Config.BleedScript);
			effect.setStats(::Remilia.Config.BleedDamage, ::Remilia.Config.BleedTurns);
			effect.setSource(_source);
			skills.add(effect);
		}
	}
	catch (e)
	{
		::Remilia.log("applyBleed error: " + e);
	}
};

