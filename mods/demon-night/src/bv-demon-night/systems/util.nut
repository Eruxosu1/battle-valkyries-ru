::BVDemonNight.log <- function( _msg )
{
	if (::BVDemonNight.setting("DebugLog") == true) ::logInfo("[Demon Night] " + _msg);
};

::BVDemonNight.warn <- function( _msg )
{
	::logWarning("[Demon Night] " + _msg);
};

::BVDemonNight.setting <- function( _id )
{
	local mod = ::BVDemonNight.Mod;
	if (mod != null && mod.ModSettings.hasSetting(_id)) return mod.ModSettings.getSetting(_id).getValue();
	local defaults = ::BVDemonNight.Config.Settings;
	return _id in defaults ? defaults[_id] : null;
};

// World flags (saved with the campaign). No custom serialization.
::BVDemonNight.hasFlag <- function( _key )
{
	return ::World.Flags.has(::BVDemonNight.Config.FlagPrefix + _key);
};

::BVDemonNight.getFlag <- function( _key, _fallback )
{
	local k = ::BVDemonNight.Config.FlagPrefix + _key;
	return ::World.Flags.has(k) ? ::World.Flags.get(k) : _fallback;
};

::BVDemonNight.setFlag <- function( _key, _value )
{
	::World.Flags.set(::BVDemonNight.Config.FlagPrefix + _key, _value);
};

// Can this hit kill a demon? Valkyrie skills and signature weapons: yes. Everything else only wounds.
// Classification is logged by the damage meter so it can be verified in a real battle.
::BVDemonNight.isDemonLethalSource <- function( _skill )
{
	if (_skill == null) return false;
	local bv = ::getroottable().rawget("BattleValkyries");
	if (bv == null) return false;
	try { if (bv.isBattleValkyriesManagedRuntimeSkill(_skill)) return true; }
	catch (e) {}
	local sid = null;
	try { sid = _skill.getID(); } catch (e) {}
	if (typeof sid == "string")
	{
		foreach (known in ::BVDemonNight.Config.ValkyrieSkillIDs) if (known == sid) return true;
	}
	try
	{
		local item = _skill.getItem();
		if (item != null)
		{
			local id = item.getID();
			if (typeof id == "string")
			{
				foreach (prefix in ::BVDemonNight.Config.SignatureWeaponIDPrefixes)
					if (id.find(prefix) == 0) return true;
			}
		}
	}
	catch (e) {}
	return false;
};
