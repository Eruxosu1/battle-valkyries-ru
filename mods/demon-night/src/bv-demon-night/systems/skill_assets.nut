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

::BVDemonNight.SkillAssets.effect <- function ( _id, _tile )
{
	try
	{
		local e = ::BVDemonNight.SkillAssets.lookup(_id);
		if (e == null || _tile == null || e.Effect == "") return;
		local tpl = ::Const.Tactical.DustParticles[0];
		::Tactical.spawnParticleEffect(false, [ e.Effect ], _tile, 0, 1, 1, tpl.SpawnRate, tpl.Stages);
	}
	catch (ex) { ::logInfo("[Demon Night][Effect] skipped " + _id + ": " + ex); }
};
