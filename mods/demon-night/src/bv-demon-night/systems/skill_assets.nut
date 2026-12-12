// Skill icons and visual effects. Data: config/skill_assets.nut (generated from the skill packs).
// Icon: gfx/ui/skills/demon_night/<id>.png, disabled: <id>_sw.png. Effect: sprite fx_<id> in the effect brush
// entity_dn_effects (packed by tools/pack_effect_brush.py). Stage II/III variants (..._ii, ..._iii) use the bid art.
// Missing entries do nothing. Unverified in game: icon loading from the zip and the effect brush.
::BVDemonNight.SkillAssets.lookup <- function ( _id )
{
	if (typeof _id != "string") return null;
	local m = ::BVDemonNight.SkillAssets.Map;
	if (m.rawin(_id)) return m[_id];
	local bid = _id;
	if (bid.len() > 3 && bid.slice(bid.len() - 3) == "_ii") bid = bid.slice(0, bid.len() - 3);
	else if (bid.len() > 4 && bid.slice(bid.len() - 4) == "_iii") bid = bid.slice(0, bid.len() - 4);
	return m.rawin(bid) ? m[bid] : null;
};

::BVDemonNight.SkillAssets.iconOf <- function ( _id )
{
	local e = ::BVDemonNight.SkillAssets.lookup(_id);
	return (e != null && e.Icon != "") ? e.Icon : "";
};

::BVDemonNight.SkillAssets.iconDisabledOf <- function ( _id )
{
	local e = ::BVDemonNight.SkillAssets.lookup(_id);
	return (e != null && e.IconDisabled != "") ? e.IconDisabled : "";
};

// Effect lifetime. The vanilla template values are used (quantity and lifetime from DustParticles). Faster effects
// made the particles repeat on the same tile, so the speed is 1.0 (no change) until a verified way is found.
::BVDemonNight.SkillAssets.EffectSpeed <- 1.0;

// Life multiplier for the effect stages: 1.5 = 50% slower than the Valkyries Hu Tao timing (about 0.55 s in total).
::BVDemonNight.SkillAssets.EffectLifeMult <- 3.25;
// Drift of the effect (diagonal, top-left to bottom-right like a blade cut). Direction and speed are tunable.
::BVDemonNight.SkillAssets.EffectDrift <- ::createVec(0.7, -0.7);
::BVDemonNight.SkillAssets.EffectSpeedPx <- 30;

::BVDemonNight.SkillAssets.stages <- function ()
{
	local k = ::BVDemonNight.SkillAssets.EffectLifeMult;
	local c0 = ::createColor("ffffff00");
	local c1 = ::createColor("ffffffff");
	local z = ::createVec(0, 0);
	local d = ::BVDemonNight.SkillAssets.EffectDrift;
	local v = ::BVDemonNight.SkillAssets.EffectSpeedPx;
	return [
		{ LifeTimeMin = 0.04 * k, LifeTimeMax = 0.04 * k, ColorMin = c0, ColorMax = c0, ScaleMin = 0.55, ScaleMax = 0.55, RotationMin = 0, RotationMax = 0, VelocityMin = 0, VelocityMax = 0, DirectionMin = z, DirectionMax = z, SpawnOffsetMin = z, SpawnOffsetMax = z },
		{ LifeTimeMin = 0.16 * k, LifeTimeMax = 0.16 * k, ColorMin = c1, ColorMax = c1, ScaleMin = 0.65, ScaleMax = 0.65, RotationMin = 0, RotationMax = 0, VelocityMin = v, VelocityMax = v, DirectionMin = d, DirectionMax = d },
		{ LifeTimeMin = 0.16 * k, LifeTimeMax = 0.16 * k, ColorMin = c0, ColorMax = c0, ScaleMin = 0.70, ScaleMax = 0.70, RotationMin = 0, RotationMax = 0, VelocityMin = v, VelocityMax = v, DirectionMin = d, DirectionMax = d }
	];
};

::BVDemonNight.SkillAssets.effect <- function ( _id, _tile )
{
	try
	{
		local e = ::BVDemonNight.SkillAssets.lookup(_id);
		if (e == null) { ::logInfo("[Demon Night][Effect] no asset for " + _id); return; }
		if (_tile == null || e.Effect == "") return;
		local tpl = ::Const.Tactical.DustParticles[0];
		// One sprite per call (quantity 1): the vanilla quantity spawned a cloud of copies of the effect.
		// Short one-shot pattern used by the Valkyries dash trail (quantity 1, lifetime 1, spawn rate 600): the effect
		// appears and fades quickly instead of lingering as the vanilla dust template does.
		// Stages copied from the Valkyries Hu Tao dash trail (three stages, about 0.36 s in total, scale 0.55 -> 0.70).
		local st = ::BVDemonNight.SkillAssets.stages();
		::Tactical.spawnParticleEffect(false, [ e.Effect ], _tile, 0, 1, 1, 600, st, ::createVec(0, 8));
		::logInfo("[Demon Night][Effect] " + e.Effect + " at " + _tile.Coords.X + "," + _tile.Coords.Y);
	}
	catch (ex) { ::logInfo("[Demon Night][Effect] skipped " + _id + ": " + ex); }
};

// Skill icon above the user at the start of a skill (same call and settings as the vanilla morale icons).
::BVDemonNight.SkillAssets.popup <- function ( _id, _user )
{
	try
	{
		local e = ::BVDemonNight.SkillAssets.lookup(_id);
		if (e == null || e.Icon == "") { ::logInfo("[Demon Night][Popup] no icon for " + _id); return; }
		if (_user == null) return;
		// The popup takes a sprite name from the icon brush (entity_dn_icons), not a file path: dn_icon_<file stem>.
		local stem = e.Icon.slice(e.Icon.find("demon_night/") + 12);
		local sprite = "dn_icon_" + stem.slice(0, stem.len() - 4);
		local S = ::Const.Tactical.Settings;
		::Tactical.spawnIconEffect(sprite, _user.getTile(), S.SkillIconOffsetX, S.SkillIconOffsetY, S.SkillIconScale, S.SkillIconFadeInDuration, S.SkillIconStayDuration, S.SkillIconFadeOutDuration, S.SkillIconMovement);
		::logInfo("[Demon Night][Popup] shown " + sprite + " for " + _id);
	}
	catch (ex) { ::logInfo("[Demon Night][Popup] skipped " + _id + ": " + ex); }
};
