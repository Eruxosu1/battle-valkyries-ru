// Visible route rules for Remilia:
// - Night King's Grace: no armor by max armor value, enabling phase passives and blood-art boosts.
// - Night King's Pride: no main/offhand item, enabling New/Red Moon arts and Remilia art lifesteal.

::Remilia.getEquippedItem <- function( _actor, _slot )
{
	if (_actor == null) return null;

	try { return _actor.getItems().getItemAtSlot(_slot); }
	catch (e) {}

	return null;
};

::Remilia.getItemArmorMax <- function( _item )
{
	if (_item == null) return 0;

	try { return _item.getArmorMax(); }
	catch (e) {}

	try { return _item.getConditionMax(); }
	catch (e) {}

	return 0;
};

::Remilia.getEquippedArmorMax <- function( _actor )
{
	local total = 0;
	try { total += ::Remilia.getItemArmorMax(::Remilia.getEquippedItem(_actor, ::Const.ItemSlot.Head)); } catch (e) {}
	try { total += ::Remilia.getItemArmorMax(::Remilia.getEquippedItem(_actor, ::Const.ItemSlot.Body)); } catch (e) {}
	return total;
};

::Remilia.hasNoArmor <- function( _actor )
{
	return ::Remilia.getEquippedArmorMax(_actor) <= ::Remilia.Config.RemiliaGraceArmorMax;
};

::Remilia.hasNoWeapons <- function( _actor )
{
	try
	{
		return ::Remilia.getEquippedItem(_actor, ::Const.ItemSlot.Mainhand) == null
			&& ::Remilia.getEquippedItem(_actor, ::Const.ItemSlot.Offhand) == null;
	}
	catch (e) {}

	return false;
};

::Remilia.isGraceActive <- function( _actor )
{
	return ::Remilia.isRemiliaActor(_actor) && ::Remilia.hasNoArmor(_actor);
};

::Remilia.isPrideActive <- function( _actor )
{
	return ::Remilia.isRemiliaActor(_actor) && ::Remilia.hasNoWeapons(_actor);
};

::Remilia.isAdvancedArtKey <- function( _artKey )
{
	return ::Remilia.getArtPhaseForKey(_artKey) > ::Remilia.Phase.Young;
};

::Remilia.canUseBloodArtByEquipment <- function( _actor, _artKey )
{
	if (::Remilia.isRemiliaActor(_actor) && ::Remilia.isAdvancedArtKey(_artKey))
	{
		return ::Remilia.isPrideActive(_actor);
	}

	return true;
};

::Remilia.isBloodArtSkill <- function( _skill )
{
	try { return _skill != null && _skill.getID().find("actives.remilia_") == 0; }
	catch (e) { return false; }
};

// 七重奏期间吸血翻倍。判定条件不变（仍然只看双手为空），这里只放大倍率。
// 常态：普通血术 25% / 碎心 50%；七重奏：50% / 100%。
::Remilia.getArtLifestealMult <- function( _actor )
{
	try
	{
		if (("hasCataclysm" in ::Remilia) && ::Remilia.hasCataclysm(_actor))
		{
			return ::Remilia.Config.CataclysmLifestealMult;
		}
	}
	catch (e) {}

	return 1.0;
};

::Remilia.canUseRemiliaArtLifesteal <- function( _actor, _skill )
{
	try
	{
		if (_skill != null && ("ArtKey" in _skill.m) && _skill.m.ArtKey == "Gungnir")
		{
			return false;
		}
	}
	catch (e) {}

	return ::Remilia.isRemiliaActor(_actor)
		&& ::Remilia.isBloodArtSkill(_skill)
		&& ::Remilia.isPrideActive(_actor);
};

::Remilia.getGraceInitiativeDamageBonus <- function( _actor )
{
	if (!::Remilia.isGraceActive(_actor)) return 0;

	local initiative = 0;
	try { initiative = _actor.getInitiative(); } catch (e) {}
	local excess = initiative - ::Remilia.Config.RemiliaGraceInitiativeThreshold;
	if (excess <= 0) return 0;

	local bonus = ::Math.floor(excess / ::Remilia.Config.RemiliaGraceInitiativePerDamage);
	if (bonus > ::Remilia.Config.RemiliaGraceInitiativeMaxDamage)
	{
		bonus = ::Remilia.Config.RemiliaGraceInitiativeMaxDamage;
	}

	return bonus;
};

::Remilia.isMeleeLifestealSkill <- function( _skill )
{
	if (_skill == null) return false;

	try { if (!_skill.isAttack()) return false; } catch (e) { return false; }
	try { if (_skill.isRanged()) return false; } catch (e) {}
	return true;
};
