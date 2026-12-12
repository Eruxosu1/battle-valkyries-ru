// Clan auras (15, from aura_pack). Clan NN -> aura brush sprite dn_aura_<aura id> (brush entity_dn_auras).
// Strength by stage: alpha and scale (set in systems/auras.nut). Wild demons have no clan, so no aura.
::BVDemonNight.AuraAssets <- {};
::BVDemonNight.AuraAssets.Clan <- {
	["01"] = { Sprite = "dn_aura_demon_aura_clan01_common", Name = "demon_aura_clan01_common" },
	["02"] = { Sprite = "dn_aura_demon_aura_clan02_horned", Name = "demon_aura_clan02_horned" },
	["03"] = { Sprite = "dn_aura_demon_aura_clan03_crimson_horned", Name = "demon_aura_clan03_crimson_horned" },
	["04"] = { Sprite = "dn_aura_demon_aura_clan04_ashen", Name = "demon_aura_clan04_ashen" },
	["05"] = { Sprite = "dn_aura_demon_aura_clan05_purple_oni", Name = "demon_aura_clan05_purple_oni" },
	["06"] = { Sprite = "dn_aura_demon_aura_clan06_olive_grotesque", Name = "demon_aura_clan06_olive_grotesque" },
	["07"] = { Sprite = "dn_aura_demon_aura_clan07_shadow_oni", Name = "demon_aura_clan07_shadow_oni" },
	["08"] = { Sprite = "dn_aura_demon_aura_clan08_many_eyed_mutant", Name = "demon_aura_clan08_many_eyed_mutant" },
	["09"] = { Sprite = "dn_aura_demon_aura_clan09_bloodthirsty", Name = "demon_aura_clan09_bloodthirsty" },
	["10"] = { Sprite = "dn_aura_demon_aura_clan10_thousand_eyes", Name = "demon_aura_clan10_thousand_eyes" },
	["11"] = { Sprite = "dn_aura_demon_aura_clan11_eye_mouth", Name = "demon_aura_clan11_eye_mouth" },
	["12"] = { Sprite = "dn_aura_demon_aura_clan12_blooming_dead", Name = "demon_aura_clan12_blooming_dead" },
	["13"] = { Sprite = "dn_aura_demon_aura_clan13_flower_nightmare", Name = "demon_aura_clan13_flower_nightmare" },
	["14"] = { Sprite = "dn_aura_demon_aura_clan14_many_eyed_abyss", Name = "demon_aura_clan14_many_eyed_abyss" },
	["15"] = { Sprite = "dn_aura_demon_aura_clan15_thousand_eyed_horror", Name = "demon_aura_clan15_thousand_eyed_horror" },
};
