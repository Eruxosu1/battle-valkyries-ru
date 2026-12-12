// Passive skill icons (data: config/passive_assets.nut). A passive shows its icon above the demon when it starts
// working or gains a charge, the same way a skill icon shows at the start of a skill: a popup from the icon brush
// (sprite dn_icon_<passive id>). Passive effects themselves are not in this file yet.
::BVDemonNight.PassiveAssets.iconOf <- function ( _id )
{
	return ::BVDemonNight.PassiveAssets.Map.rawin(_id) ? ::BVDemonNight.PassiveAssets.Map[_id].Icon : "";
};

::BVDemonNight.PassiveAssets.popup <- function ( _id, _user )
{
	try
	{
		if (!::BVDemonNight.PassiveAssets.Map.rawin(_id) || _user == null) return;
		local sprite = ::BVDemonNight.PassiveAssets.Map[_id].Sprite;
		local S = ::Const.Tactical.Settings;
		::Tactical.spawnIconEffect(sprite, _user.getTile(), S.SkillIconOffsetX, S.SkillIconOffsetY, S.SkillIconScale, S.SkillIconFadeInDuration, S.SkillIconStayDuration, S.SkillIconFadeOutDuration, S.SkillIconMovement);
		::logInfo("[Demon Night][Passive] popup " + sprite + " for " + _user.getName());
	}
	catch (e) { ::logInfo("[Demon Night][Passive] popup skipped " + _id + ": " + e); }
};
