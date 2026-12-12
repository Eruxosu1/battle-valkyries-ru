// Demon Night registry (TZ sections 2-4, stage 1). DATA ONLY: no skills are granted from here yet.
// Four independent axes: family (body and fighting style), clan (unique abilities), stage (I wild/clan base,
// II awakened, III evolved; stages are development, not ranks), and the allowed skill pools.
// Clans belong to exactly one family; a clan demon gets its family pools plus its own clan abilities only.
::BVDemonNight.Registry <- {

	Families = {
		carnivore = {
			Name = "Плотоядные",
			Clans = [ "01", "07", "09" ],
			Move = [ "bv_demon_night.move.shadow_step", "bv_demon_night.move.moon_leap", "bv_demon_night.move.vanish_strike" ],
			Attacks = [ "Когтистый разрез", "Разрывающий укус", "Рассечение двумя когтями", "Хищный прыжок", "Раздирающий вихрь" ],
			AttackIds = [ "bv_demon_night.attack.carnivore.blood_clot", "bv_demon_night.attack.carnivore.claw_cut", "bv_demon_night.attack.carnivore.bite", "bv_demon_night.attack.carnivore.twin_claw", "bv_demon_night.attack.carnivore.pounce", "bv_demon_night.attack.carnivore.whirl" ],
			AttackIdsII = [ "bv_demon_night.attack.carnivore.claw_cut_ii", "bv_demon_night.attack.carnivore.bite_ii", "bv_demon_night.attack.carnivore.twin_claw_ii", "bv_demon_night.attack.carnivore.pounce_ii", "bv_demon_night.attack.carnivore.whirl_ii" , "bv_demon_night.attack.carnivore.blood_clot_ii" ],
			AttackIdsIII = [ "bv_demon_night.attack.carnivore.claw_cut_iii", "bv_demon_night.attack.carnivore.bite_iii", "bv_demon_night.attack.carnivore.twin_claw_iii", "bv_demon_night.attack.carnivore.pounce_iii", "bv_demon_night.attack.carnivore.whirl_iii" , "bv_demon_night.attack.carnivore.blood_clot_iii" ],
			RangedAttack = "Кровавый сгусток"
		},
		oni = {
			Name = "Они",
			Clans = [ "02", "03", "04", "05" ],
			Move = [ "bv_demon_night.move.double_step", "bv_demon_night.move.wind_echo", "bv_demon_night.move.frost_stride" ],
			Attacks = [ "Сокрушающий кулак", "Таран рогами", "Багровый разлом", "Размашистый удар", "Удар с прыжка" ],
			AttackIds = [ "bv_demon_night.attack.oni.crimson_blow", "bv_demon_night.attack.oni.crushing_fist", "bv_demon_night.attack.oni.horn_ram", "bv_demon_night.attack.oni.crimson_rift", "bv_demon_night.attack.oni.wide_swing", "bv_demon_night.attack.oni.jump_strike" ],
			AttackIdsII = [ "bv_demon_night.attack.oni.crushing_fist_ii", "bv_demon_night.attack.oni.horn_ram_ii", "bv_demon_night.attack.oni.crimson_rift_ii", "bv_demon_night.attack.oni.wide_swing_ii", "bv_demon_night.attack.oni.jump_strike_ii" , "bv_demon_night.attack.oni.crimson_blow_ii" ],
			AttackIdsIII = [ "bv_demon_night.attack.oni.crimson_rift_iii", "bv_demon_night.attack.oni.crushing_fist_iii", "bv_demon_night.attack.oni.horn_ram_iii", "bv_demon_night.attack.oni.jump_strike_iii", "bv_demon_night.attack.oni.wide_swing_iii" , "bv_demon_night.attack.oni.crimson_blow_iii" ],
			RangedAttack = "Багровый удар"
		},
		grotesque = {
			Name = "Гротескные",
			Clans = [ "06" ],
			Move = [ "bv_demon_night.move.slime_sink", "bv_demon_night.move.kraken_rush", "bv_demon_night.move.pull_thread" ],
			Attacks = [ "Щупальцевый удар", "Многорукий разрыв", "Органический захват", "Веер конечностей", "Выстрел наростом" ],
			AttackIds = [ "bv_demon_night.attack.grotesque.tentacle_strike", "bv_demon_night.attack.grotesque.multi_rend", "bv_demon_night.attack.grotesque.organic_grip", "bv_demon_night.attack.grotesque.limb_fan", "bv_demon_night.attack.grotesque.growth_shot" ],
			AttackIdsII = [ "bv_demon_night.attack.grotesque.tentacle_strike_ii", "bv_demon_night.attack.grotesque.multi_rend_ii", "bv_demon_night.attack.grotesque.organic_grip_ii", "bv_demon_night.attack.grotesque.limb_fan_ii", "bv_demon_night.attack.grotesque.growth_shot_ii" ],
			AttackIdsIII = [ "bv_demon_night.attack.grotesque.growth_shot_iii", "bv_demon_night.attack.grotesque.limb_fan_iii", "bv_demon_night.attack.grotesque.multi_rend_iii", "bv_demon_night.attack.grotesque.organic_grip_iii", "bv_demon_night.attack.grotesque.tentacle_strike_iii" ],
			RangedAttack = "Выстрел наростом"
		},
		ocular = {
			Name = "Окоморфы",
			Clans = [ "08", "10", "11", "14", "15" ],
			Move = [ "bv_demon_night.move.shade_swap", "bv_demon_night.move.ghost_ring", "bv_demon_night.move.rift" ],
			Attacks = [ "Глазное копьё", "Множественный выстрел", "Слежение за целью", "Пасть бездны", "Град глаз" ],
			AttackIds = [ "bv_demon_night.attack.ocular.eye_lance", "bv_demon_night.attack.ocular.multi_shot", "bv_demon_night.attack.ocular.target_lock", "bv_demon_night.attack.ocular.maw_abyss", "bv_demon_night.attack.ocular.eye_hail" ],
			AttackIdsII = [ "bv_demon_night.attack.ocular.eye_lance_ii", "bv_demon_night.attack.ocular.multi_shot_ii", "bv_demon_night.attack.ocular.target_lock_ii", "bv_demon_night.attack.ocular.maw_abyss_ii", "bv_demon_night.attack.ocular.eye_hail_ii" ],
			AttackIdsIII = [ "bv_demon_night.attack.ocular.eye_hail_iii", "bv_demon_night.attack.ocular.eye_lance_iii", "bv_demon_night.attack.ocular.maw_abyss_iii", "bv_demon_night.attack.ocular.multi_shot_iii", "bv_demon_night.attack.ocular.target_lock_iii" ],
			RangedAttack = "Глазное копьё"
		},
		florid = {
			Name = "Флориды",
			Clans = [ "12", "13" ],
			Move = [ "bv_demon_night.move.mist_glide", "bv_demon_night.move.night_crossing", "bv_demon_night.move.behind_shadow" ],
			Attacks = [ "Корневой удар", "Хлыст лианы", "Ядовитое цветение", "Цветочная ловушка", "Шипастый залп" ],
			AttackIds = [ "bv_demon_night.attack.florid.root_strike", "bv_demon_night.attack.florid.vine_whip", "bv_demon_night.attack.florid.poison_bloom", "bv_demon_night.attack.florid.bloom_trap", "bv_demon_night.attack.florid.thorn_volley" ],
			AttackIdsII = [ "bv_demon_night.attack.florid.root_strike_ii", "bv_demon_night.attack.florid.vine_whip_ii", "bv_demon_night.attack.florid.poison_bloom_ii", "bv_demon_night.attack.florid.bloom_trap_ii", "bv_demon_night.attack.florid.thorn_volley_ii" ],
			AttackIdsIII = [ "bv_demon_night.attack.florid.bloom_trap_iii", "bv_demon_night.attack.florid.poison_bloom_iii", "bv_demon_night.attack.florid.root_strike_iii", "bv_demon_night.attack.florid.thorn_volley_iii", "bv_demon_night.attack.florid.vine_whip_iii" ],
			RangedAttack = "Шипастый залп"
		}
	},

	Clans = {
		["01"] = { Name = "Обыкновенный", Family = "carnivore", Abilities = [ "Кровавый укус", "Охотничий рывок" ], AbilityIds = [ "bv_demon_night.clan.01.blood_bite", "bv_demon_night.clan.01.hunt_dash" ], AbilityIdsII = [ "bv_demon_night.clan.01.blood_bite_ii", "bv_demon_night.clan.01.hunt_dash_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.01.blood_bite_iii", "bv_demon_night.clan.01.hunt_dash_iii" ] },
		["02"] = { Name = "Рогатый", Family = "oni", Abilities = [ "Таран рогами ярости", "Пробивной удар" ], AbilityIds = [ "bv_demon_night.clan.02.horn_ram_fury", "bv_demon_night.clan.02.piercing_blow" ], AbilityIdsII = [ "bv_demon_night.clan.02.horn_ram_fury_ii", "bv_demon_night.clan.02.piercing_blow_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.02.horn_ram_fury_iii", "bv_demon_night.clan.02.piercing_blow_iii" ] },
		["03"] = { Name = "Багровый рогатый", Family = "oni", Abilities = [ "Кровавые когти", "Багровый разлом крови" ], AbilityIds = [ "bv_demon_night.clan.03.bloody_claws", "bv_demon_night.clan.03.crimson_split" ], AbilityIdsII = [ "bv_demon_night.clan.03.bloody_claws_ii", "bv_demon_night.clan.03.crimson_split_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.03.bloody_claws_iii", "bv_demon_night.clan.03.crimson_split_iii" ] },
		["04"] = { Name = "Пепельный рогач", Family = "oni", Abilities = [ "Пепельный скачок", "Рассечение" ], AbilityIds = [ "bv_demon_night.clan.04.ash_leap", "bv_demon_night.clan.04.slash" ], AbilityIdsII = [ "bv_demon_night.clan.04.ash_leap_ii", "bv_demon_night.clan.04.slash_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.04.ash_leap_iii", "bv_demon_night.clan.04.slash_iii" ] },
		["05"] = { Name = "Пурпурный Они", Family = "oni", Abilities = [ "Демонический захват", "Пурпурная волна" ], AbilityIds = [ "bv_demon_night.clan.05.demonic_grasp", "bv_demon_night.clan.05.purple_wave" ], AbilityIdsII = [ "bv_demon_night.clan.05.demonic_grasp_ii", "bv_demon_night.clan.05.purple_wave_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.05.demonic_grasp_iii", "bv_demon_night.clan.05.purple_wave_iii" ] },
		["06"] = { Name = "Оливковый гротеск", Family = "grotesque", Abilities = [ "Щупальцевый захват", "Многорукий удар" ], AbilityIds = [ "bv_demon_night.clan.06.tentacle_grip", "bv_demon_night.clan.06.many_arms" ], AbilityIdsII = [ "bv_demon_night.clan.06.tentacle_grip_ii", "bv_demon_night.clan.06.many_arms_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.06.many_arms_iii", "bv_demon_night.clan.06.tentacle_grip_iii" ] },
		["07"] = { Name = "Сумрачный Они", Family = "carnivore", Abilities = [ "Теневая поступь", "Удар из сумрака" ], AbilityIds = [ "bv_demon_night.clan.07.shadow_walk", "bv_demon_night.clan.07.shadow_strike" ], AbilityIdsII = [ "bv_demon_night.clan.07.shadow_walk_ii", "bv_demon_night.clan.07.shadow_strike_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.07.shadow_walk_iii", "bv_demon_night.clan.07.shadow_strike_iii" ] },
		["08"] = { Name = "Многоглазый мутант", Family = "ocular", Abilities = [ "Всевидящая метка", "Глазной выстрел" ], AbilityIds = [ "bv_demon_night.clan.08.all_seeing_mark", "bv_demon_night.clan.08.eye_shot" ], AbilityIdsII = [ "bv_demon_night.clan.08.all_seeing_mark_ii", "bv_demon_night.clan.08.eye_shot_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.08.all_seeing_mark_iii", "bv_demon_night.clan.08.eye_shot_iii" ] },
		["09"] = { Name = "Кровожадный многозубый", Family = "carnivore", Abilities = [ "Мясорубка", "Разрывающий укус ужаса" ], AbilityIds = [ "bv_demon_night.clan.09.meat_grinder", "bv_demon_night.clan.09.rending_bite" ], AbilityIdsII = [ "bv_demon_night.clan.09.meat_grinder_ii", "bv_demon_night.clan.09.rending_bite_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.09.meat_grinder_iii", "bv_demon_night.clan.09.rending_bite_iii" ] },
		["10"] = { Name = "Тысячеглазый", Family = "ocular", Abilities = [ "Тысяча взглядов", "Град снарядов" ], AbilityIds = [ "bv_demon_night.clan.10.thousand_gazes", "bv_demon_night.clan.10.projectile_barrage" ], AbilityIdsII = [ "bv_demon_night.clan.10.thousand_gazes_ii", "bv_demon_night.clan.10.projectile_barrage_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.10.projectile_barrage_iii", "bv_demon_night.clan.10.thousand_gazes_iii" ] },
		["11"] = { Name = "Глазастая пасть", Family = "ocular", Abilities = [ "Раскрытая бездна", "Пожирающий бросок" ], AbilityIds = [ "bv_demon_night.clan.11.open_abyss", "bv_demon_night.clan.11.devouring_hurl" ], AbilityIdsII = [ "bv_demon_night.clan.11.open_abyss_ii", "bv_demon_night.clan.11.devouring_hurl_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.11.devouring_hurl_iii", "bv_demon_night.clan.11.open_abyss_iii" ] },
		["12"] = { Name = "Цветущий мертвец", Family = "florid", Abilities = [ "Цветочное восстановление", "Корневой захват" ], AbilityIds = [ "bv_demon_night.clan.12.bloom_restore", "bv_demon_night.clan.12.root_seize" ], AbilityIdsII = [ "bv_demon_night.clan.12.bloom_restore_ii", "bv_demon_night.clan.12.root_seize_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.12.bloom_restore_iii", "bv_demon_night.clan.12.root_seize_iii" ] },
		["13"] = { Name = "Цветочный кошмар", Family = "florid", Abilities = [ "Ядовитое цветение кошмара", "Споры кошмара" ], AbilityIds = [ "bv_demon_night.clan.13.nightmare_bloom", "bv_demon_night.clan.13.nightmare_spores" ], AbilityIdsII = [ "bv_demon_night.clan.13.nightmare_bloom_ii", "bv_demon_night.clan.13.nightmare_spores_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.13.nightmare_bloom_iii", "bv_demon_night.clan.13.nightmare_spores_iii" ] },
		["14"] = { Name = "Многоглазая бездна", Family = "ocular", Abilities = [ "Глазастый разлом", "Бездонное поле" ], AbilityIds = [ "bv_demon_night.clan.14.gaze_rift", "bv_demon_night.clan.14.bottomless_field" ], AbilityIdsII = [ "bv_demon_night.clan.14.gaze_rift_ii", "bv_demon_night.clan.14.bottomless_field_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.14.bottomless_field_iii", "bv_demon_night.clan.14.gaze_rift_iii" ] },
		["15"] = { Name = "Тысячеглазый ужас", Family = "ocular", Abilities = [ "Всевидящее проклятие", "Око разрушения" ], AbilityIds = [ "bv_demon_night.clan.15.all_seeing_curse", "bv_demon_night.clan.15.eye_of_ruin" ], AbilityIdsII = [ "bv_demon_night.clan.15.all_seeing_curse_ii", "bv_demon_night.clan.15.eye_of_ruin_ii" ], AbilityIdsIII = [ "bv_demon_night.clan.15.all_seeing_curse_iii", "bv_demon_night.clan.15.eye_of_ruin_iii" ] }
	},

	Stages = [ "I", "II", "III" ],
	MovePoolPerRound = 4,

	// A profile is the demon's type: family always; clan optional (wild demons have none); stage I by default.
	function profile( _family, _clan = null, _stage = "I" )
	{
		local f = this.Families[_family];
		return {
			Family = _family,
			FamilyName = f.Name,
			Clan = _clan,
			ClanName = _clan != null ? this.Clans[_clan].Name : null,
			Stage = _stage,
			FamilyMove = f.Move,
			FamilyAttacks = f.Attacks,
			FamilyRanged = f.RangedAttack,
			ClanAbilities = _clan != null ? this.Clans[_clan].Abilities : [],
			MovePoolPerRound = this.MovePoolPerRound
		};
	},

	// Checks the catalogue: 5 families, 15 clans, each clan in exactly one family and listed there. Returns errors.
	function validate()
	{
		local errors = [];
		local seen = {};
		foreach (fid, f in this.Families)
		{
			foreach (c in f.Clans)
			{
				if (!(c in this.Clans)) { errors.push("family " + fid + " lists unknown clan " + c); continue; }
				if (c in seen) errors.push("clan " + c + " in two families");
				seen[c] <- fid;
				if (this.Clans[c].Family != fid) errors.push("clan " + c + " family mismatch");
			}
		}
		foreach (c, d in this.Clans)
		{
			if (!(c in seen)) errors.push("clan " + c + " not in any family");
		}
		if (this.Families.len() != 5) errors.push("expected 5 families");
		if (this.Clans.len() != 15) errors.push("expected 15 clans");
		return errors;
	}
};

// Load-time check (logged once): the catalogue must be consistent before any profile is used.
try
{
	local errs = ::BVDemonNight.Registry.validate();
	if (errs.len() == 0) ::logInfo("[Demon Night][Registry] ok: 5 families, 15 clans");
	else foreach (e in errs) ::logWarning("[Demon Night][Registry] " + e);
}
catch (e) { ::logWarning("[Demon Night][Registry] check failed: " + e); }
