// Central tunables for the Remilia mod.
::Remilia.Config <- {
	// Skill id of the Remilia trait.
	TraitID = "trait.remilia",
	TraitScript = "scripts/skills/traits/remilia_trait",
	// Scarlet mansion poise, granted to every Kindred of Remilia's line.
	FamilyTraitID = "trait.remilia_rosenberg_family",
	FamilyTraitScript = "scripts/skills/traits/remilia_rosenberg_family_trait",
	// "Responsibility": lower Kindred share the weight of the next generation. Remilia herself is
	// exempt. Burden = sum over living Kindred of the next rank who are Starving/Frenzied.
	// It subtracts (burden) from ALL attributes and worsens combat by burden*ResponsibilityDamagePer
	// (less damage dealt, more taken). Ongoing while a childe suffers (clears when fed); a childe
	// dying while Starving/Frenzied adds grief for ResponsibilityGriefDays.
	ResponsibilityTraitID = "trait.remilia_responsibility",
	ResponsibilityTraitScript = "scripts/skills/traits/remilia_responsibility_trait",
	ResponsibilityStarving = 5,       // burden from a next-generation Kindred that is Starving
	ResponsibilityFrenzied = 5,      // burden from a next-generation Kindred that is Frenzied
	ResponsibilityGrief = 15,         // grief added when a direct descendant dies while suffering
	ResponsibilityGriefDays = 5,      // days the grief lasts
	ResponsibilityDamagePer = 0.005,  // damage dealt -/taken + per burden point (burden 10 => -/+5%)

	// Remilia Scarlet battle tuning.
	RemiliaRank = 1,
	YoungMoonThreshold = 0,
	NewMoonThreshold = 50,
	RedMoonThreshold = 100,
	RedMoonUpkeep = 0,
	NewMoonEffectScript = "scripts/skills/effects/remilia_new_moon_effect",
	RedMoonEffectScript = "scripts/skills/effects/remilia_red_moon_effect",
	NightlessCastleUsedEffectScript = "scripts/skills/effects/remilia_nightless_castle_used_effect",
	RemiliaGraceScript = "scripts/skills/special/remilia_jigong_skill",
	RemiliaPrideScript = "scripts/skills/special/remilia_pride_skill",
	RemiliaGraceArmorMax = 0,
	RemiliaGraceHitpointsMult = 3.0,
	// BB 的公式是 getHitpointsMax() = floor(Hitpoints × HitpointsMult)，
	// 固定值是在**乘之前**加进 Hitpoints 的，不是乘完再加。
	// 目标：基础 100 → 零护甲 375，反推 (100 + 25) × 3.0 = 375。
	RemiliaGraceHitpointsFlat = 25,
	RemiliaGraceInitiativeThreshold = 120,
	RemiliaGraceInitiativePerDamage = 25,
	RemiliaGraceInitiativeMaxDamage = 12,
	RemiliaBaseVision = 8,
	RemiliaNightVisionBonus = 2,
	// Phase action-point floors (unarmored/grace form): New Moon = 二阶段, Red Moon = 三阶段.
	// Moon-phase bonuses accumulate (they never replace one another).
	YoungMoonInitiativeBonus = 3,   // 幼月基础月相加成（始终生效，累加进新月/红月）
	NewMoonStatBonus = 3,
	RedMoonStatBonus = 3,
	NewMoonActionPoints = 12,
	RedMoonActionPoints = 16,
	RedMoonInitiativeBonus = 6,
	// Legends damage profile: keep Vanilla 2.0 triggers/mechanics, raise damage growth only.
	RemiliaSkillBonusYoung = 1.10,
	RemiliaSkillBonusNew = 1.20,
	RemiliaSkillBonusRed = 1.30,
	RemiliaLevelBonusYoung = 0.05,
	RemiliaLevelBonusNew = 0.06,
	RemiliaLevelBonusRed = 0.08,
	NewMoonArtDamageMult = 1.25,
	RedMoonArtDamageMult = 1.50,
	ArtStatOverflowThreshold = 120,
	ArtStatOverflowPerPercent = 2,
	ArtStatOverflowMaxPercent = 50,
	ArtDefaultDirectDamage = 0.0,
	ArtArmorDamageMult = 1.0,
	MissSoundMelee = [
		"sounds/combat/swing_01.wav",
		"sounds/combat/swing_02.wav",
		"sounds/combat/swing_03.wav"
	],
	MissSoundRanged = [
		"sounds/combat/bolt_shot_miss_01.wav",
		"sounds/combat/bolt_shot_miss_02.wav",
		"sounds/combat/bolt_shot_miss_03.wav"
	],
	ArtBleedScalingBonusMult = 0.50,
	VampireStingDamage = 35,
	VampireStingBleedDamage = 3,
	VampireStingBleedTurns = 2,
	BloodMarkDamage = 0,
	BloodMarkBleedDamage = 3,
	BloodMarkBleedTurns = 5,
	BloodMarkTurns = 5,
	BloodBatDamage = 36,
	BloodBatBleedDamage = 3,
	BloodBatBleedTurns = 2,
	BloodRiverDamage = 12,
	BloodRiverBleedDamage = 3,
	BloodRiverBleedTurns = 2,
	BloodRiverMarkTurns = 3,
	ForeverScarletDamage = 65,
	// 2026-07-27 修订：碎心常态 50%，七重奏期间由 CataclysmLifestealMult 翻倍到 100%
	ForeverScarletLifesteal = 0.50,
	ForeverScarletReduction = 0.05,
	ForeverScarletTurns = 2,
	RedMoonArrivalDamage = 130,
	RedMoonArrivalBleedDamage = 8,
	RedMoonArrivalBleedTurns = 2,
	GungnirDamage = 9999,
	NightlessCastleRadius = 20,
	NightlessCastleDamage = 55,
	NightlessCastleBleedDamage = 6,
	NightlessCastleBleedTurns = 2,
	NightlessCastleDebuffTurns = 1,
	NightlessCastleDebuff = 15,
	NightlessCastleStunChance = 25,
	BloodMajestyPenalty = 20,

	// --- Bloody Cataclysm ---
	// Remilia-only last-stand form. The trigger is checked before damage is applied so the
	// threshold-crossing hit also benefits from the reduction.
	CataclysmEffectID = "effects.remilia_bloody_cataclysm",
	CataclysmEffectScript = "scripts/skills/effects/remilia_bloody_cataclysm_effect",
	CataclysmThreshold = 0.30,
	// 【6 -> 3，2026-07-28 平衡】血术 5 AP，所以「每回合能放几发」的分界点在 10 / 15 / 20 AP，
	// 而一发无视护甲的血术对重甲目标 ≈ 3.7 个原版佣兵的一次挥砍。+6 会让红月从 3 发变 4 发
	// （15.8x -> 21.4x）。+3 正好砍掉多出来的那一发，同时保留「早期阶段触发时救场更明显」：
	//   幼月 9+3=12 -> 2 发（原 1 发）  新月 12+3=15 -> 3 发  红月 16+3=19 -> 3 发（不再是 4）
	// 用户定档：常态 3x 只描述一阶段，新月/红月的 8~16x 可接受，只压七重奏这一档。
	// 详见 文档\强度评估_20260728.md
	CataclysmActionPointBonus = 3,
	CataclysmInitiativeMult = 1.50,
	CataclysmDamageReduction = 0.50,
	CataclysmFatigueRecoveryBonus = 30,   // extra Fatigue recovered at the start of each turn while in the Septet
	CataclysmEyesSprite = "remilia_cataclysm_eyes",
	CataclysmEyesBrush = "",
	CataclysmEyesColor = "#ffffff",
	CataclysmEyesScale = 1.00,
	CataclysmEyesOffsetX = 0,
	CataclysmEyesOffsetY = 0,
	CataclysmEyesAlpha = 255,
	CataclysmEyesBrightness = 1.00,

	// Lifesteal: Remilia only steals life through her own Blood Arts while unarmed. Lesser Kindred
	// must activate Vampire Fork before melee hitpoint damage can heal them; bleed ticks feed the
	// pool instead. The melee curve starts at rank 2 and never drops below the vampire floor.
	// 2026-07-27 修订：空手（夜之王的高傲）常态 25%，七重奏期间翻倍到 50%。
	// 判定条件不变，仍然只看双手为空、不看护甲。非空手任何状态均为 0。
	LifestealArtBase = 0.25, LifestealArtPerRank = 0.00, LifestealArtMin = 0.25,
	// 七重奏期间的吸血倍率：普通血术 25%→50%，碎心 50%→100%
	CataclysmLifestealMult = 2.0,
	// Lesser Kindred active melee: second generation = 10%, third = 9%, etc.; minimum 5%.
	LifestealMeleeBase = 0.08, LifestealMeleePerRank = 0.01, LifestealMeleeMin = 0.04,

	// --- Bleed ---
	// Every Remilia attack that draws blood inflicts (or refreshes) this bleed.
	BleedScript = "scripts/skills/effects/remilia_bleed_effect",
	BleedDamage = 3,                 // Hitpoints drained from the victim per turn while bleeding
	BleedTurns = 2,                  // turns the bleed lasts (refreshed on every new hit)
	BleedMinDamage = 1,              // min Hitpoint damage a hit must deal to inflict the bleed

	// --- Blood pool (shared by all Remilias in the current battle) ---
	// The pool starts at 0 each battle, fills from bleed + kills, and is spent by Blood Arts.
	PoolMax = 1000,                  // hard cap on the shared pool
	BloodPerBleedDamage = 0.5,       // pool gained per point of bleed damage drained (feeding)
	BloodPerKill = 25,               // pool gained whenever an enemy dies during the battle

	// --- Blood Arts (shared) ---
	// Arts auto-spend the pool clamped to [MinCost, MaxCost]; if the pool is below MinCost the
	// shortfall is paid from the caster's Hitpoints. Damage = BaseDamage + consumed*BloodDamageRatio
	// + rank bonus, where rank bonus = max(0, ArtRankBonusBase - KindredRank).
	BloodDamageRatio = 0.08,          // damage added per point of blood consumed
	ArtRankBonusBase = 8,           // rank bonus = this - KindredRank (First Kindred = rank 1)
	// Every Art: Script, Shape, Name, Desc, MinCost, MaxCost, AP, Fatigue, and shape params.
	// Shapes: self_aoe (Radius), self_heal (BaseHeal), line (Length), cone, cone_behind.
	//
	// 【伤害区间 2026-07-28】每个 Art 都要写 BaseDamageMin / BaseDamageMax。
	// 区间机制（rollDamage / getDamagePreview / formatAmountRange）在 remilia_art_skill.nut
	// 里早就实现好了，缺哪个 Art 的 Min/Max 就退化成 BaseDamage 的固定值——
	// 之前只有绯红之击写了，所以其余全是定值。
	//
	// 定档：蕾米莉亚 = BaseDamage 的 ±10%（原版武器大约 ±25~30%，她刻意更稳）。
	// 唯一例外是神枪「冈格尼尔」，固定 9999 无视护甲，不设区间。
	// BaseDamage 保留不动：它仍是 tooltip 描述和其他计算的基准值。
	Arts = {
		Bloodfeast = {
			Script = "scripts/skills/actives/remilia_bloodfeast_skill",
			Shape = "self_aoe", Radius = 1,
			Name = "blood feast time",
			Desc = "A blood feast breaks out, tearing apart all nearby enemies and causing them to Bleeding. Consume the blood in the vampire Blood Pool; the shortfall will be paid with your own life. The more blood consumed, the higher the damage.",
			MinCost = 10, MaxCost = 100, BaseDamage = 10, BaseDamageMin = 9, BaseDamageMax = 11, AP = 3, Fatigue = 10
		},
		QuenchThirst = {
			Script = "scripts/skills/actives/remilia_quench_thirst_skill",
			Shape = "self_heal",
			Name = "quench thirst",
			Desc = "Drink the blood of vampires Blood Pool to heal wounds. Restores health; the more blood consumed, the more restored.",
			MinCost = 10, MaxCost = 100, BaseHeal = 10, AP = 3, Fatigue = 10
		},
		Impaled = {
			Script = "scripts/skills/actives/remilia_impaled_skill",
			Shape = "line", Length = 2,
			Name = "Blood Art：piercing",
			Desc = "Pierce an enemy and the target behind him with blood stabs, causing both to Bleeding.",
			MinCost = 10, MaxCost = 300, BaseDamage = 30, BaseDamageMin = 27, BaseDamageMax = 33, AP = 4, Fatigue = 10
		},
		VampireSting = {
			Script = "scripts/skills/actives/remilia_vampire_sting_skill",
			Shape = "target", Range = 1,
			Name = "Crimson Strike",
			Desc = "The crimson claw marks drew an elegant arc under the moon. \n\n Melee single target Blood Art, causing damage and applying Bleeding; damage increases with level, and is converted into additional damage by melee skill overflow.",
			Icon = "skills/remilia_vampire_sting.png", IconDisabled = "skills/remilia_vampire_sting_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 35, BaseDamageMin = 32, BaseDamageMax = 39, AP = 4, Fatigue = 8
		},
		BloodMark = {
			Script = "scripts/skills/actives/remilia_blood_mark_skill",
			Shape = "target", Range = 5,
			Name = "Red Magic",
			Desc = "A small red magic circle pinned the fate of the prey in place. \n\n marks a single target and applies a small Bleeding for a long time; Remilia ignores armor when attacking Blood Mark targets, and Bleeding increases with level and remote skill overflow.",
			Icon = "skills/remilia_blood_mark.png", IconDisabled = "skills/remilia_blood_mark_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 0, DirectDamage = false, AP = 2, Fatigue = 5
		},
		BloodBat = {
			Script = "scripts/skills/actives/remilia_blood_bat_skill",
			Shape = "leap_aoe", Range = 6, Radius = 1,
			Name = "Vampire Raid",
			Desc = "The night disperses into bats and then closes up again around its prey. \n\n Teleports to the target location, causes damage to enemies around the landing point and applies Bleeding; the damage increases with the level, and the overflow of the initiative value is converted into additional damage.",
			Icon = "skills/remilia_blood_bat.png", IconDisabled = "skills/remilia_blood_bat_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 36, BaseDamageMin = 32, BaseDamageMax = 40, AP = 4, Fatigue = 18
		},
		BloodRiver = {
			Script = "scripts/skills/actives/remilia_blood_river_skill",
			Shape = "self_aoe", Radius = 2,
			Name = "Scarlet Destiny",
			Desc = "The ability to control your destiny. \n\n marks nearby enemies and applies medium Bleeding; the marked person ignores armor when attacked by Remilia, and Bleeding increases with level and remote skill overflow.",
			Icon = "skills/remilia_blood_river.png", IconDisabled = "skills/remilia_blood_river_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 12, BaseDamageMin = 11, BaseDamageMax = 13, AP = 4, Fatigue = 18
		},
		ForeverScarlet = {
			Script = "scripts/skills/actives/remilia_forever_scarlet_skill",
			Shape = "target", Range = 5,
			Name = "Heartbroken",
			Desc = "The ability to break hearts. \n\nRemote single target blood-suckingBlood Art, causing high damage and restoring its own life, while gaining short-term damage reduction; damage increases with level and remote skill overflow.",
			Icon = "skills/remilia_forever_scarlet.png", IconDisabled = "skills/remilia_forever_scarlet_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 65, BaseDamageMin = 59, BaseDamageMax = 72, AP = 5, Fatigue = 25
		},
		RedMoonArrival = {
			Script = "scripts/skills/actives/remilia_red_moon_arrival_skill",
			Shape = "leap_aoe", Range = 8, Radius = 1,
			Name = "Red Moon Arrival",
			Desc = "The Demon King arrives. \n\n Teleports to the target location, causing high damage and strong Bleeding to enemies around the landing point; the damage increases with the level, and the initiative value overflow is converted into additional damage.",
			Icon = "skills/remilia_red_moon_arrival.png", IconDisabled = "skills/remilia_red_moon_arrival_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 130, BaseDamageMin = 117, BaseDamageMax = 143, AP = 5, Fatigue = 30
		},
		Gungnir = {
			Script = "scripts/skills/actives/remilia_gungnir_skill",
			Shape = "target", Range = 8,
			Name = "Divine Gun \"Gungnir\"",
			Desc = "Through the spear of destiny. \n\nCan only be used once per battle, without normal hit judgment, causing a fixed 9999 points of health damage that ignores armor.",
			Icon = "skills/remilia_gungnir.png", IconDisabled = "skills/remilia_gungnir_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 9999, AP = 7, Fatigue = 60
		},
		NightlessCastle = {
			Script = "scripts/skills/actives/remilia_nightless_castle_skill",
			Shape = "self_aoe", Radius = 20,
			Name = "Scarlet Nightless Castle",
			Desc = "The hunt begins tonight. \n\n can only be used once per battle, causing damage to enemies in the entire screen, Bleeding, stun check, weakening attack and defense, and purifying Remilia with full blood; the damage increases with the level, and is converted into additional damage by the initiative value overflow.",
			Icon = "skills/remilia_nightless_castle.png", IconDisabled = "skills/remilia_nightless_castle_sw.png",
			MinCost = 0, MaxCost = 0, BaseDamage = 55, BaseDamageMin = 50, BaseDamageMax = 61, AP = 9, Fatigue = 40
		},
		Slash = {
			Script = "scripts/skills/actives/remilia_slash_skill",
			Shape = "cone",
			Name = "Blood Art: Blood Arc Slash",
			Desc = "Swing out a bloody arc, sweeping across the three enemies in front and causing them to Bleeding.",
			MinCost = 10, MaxCost = 300, BaseDamage = 30, BaseDamageMin = 27, BaseDamageMax = 33, AP = 4, Fatigue = 10
		},
		Hunting = {
			Script = "scripts/skills/actives/remilia_hunting_skill",
			Shape = "leap", Range = 3,
			Name = "Blood Art: Hunting Raid",
			Desc = "Turn into an afterimage and fly across the battlefield, pounce on distant enemies, tear them apart and make them Bleeding.",
			MinCost = 10, MaxCost = 300, BaseDamage = 30, BaseDamageMin = 27, BaseDamageMax = 33, AP = 4, Fatigue = 10
		},
		Sanguine = {
			Script = "scripts/skills/actives/remilia_sanguine_skill",
			Shape = "cone_behind",
			Name = "Blood Art: Crimson Slash",
			Desc = "A deeper crimson sweep, slicing through the front row of enemies and targets behind them, causing Bleeding to all hit.",
			MinCost = 100, MaxCost = 300, BaseDamage = 60, BaseDamageMin = 54, BaseDamageMax = 66, AP = 5, Fatigue = 40
		},
		Ecstasy = {
			Script = "scripts/skills/actives/remilia_ecstasy_skill",
			Shape = "line", Length = 2,
			Name = "Blood Art: ecstasy",
			Desc = "Unleashes a terrifying blast of blood that pierces an enemy and those behind them, causing them to Bleeding.",
			MinCost = 100, MaxCost = 500, BaseDamage = 100, BaseDamageMin = 90, BaseDamageMax = 110, AP = 5, Fatigue = 40
		},
		Ancestral = {
			Script = "scripts/skills/actives/remilia_ancestral_skill",
			Shape = "self_aoe", Radius = 2, FirstKindredOnly = true,
			Name = "SublimationBlood Art: Ancestral Blood Explosion",
			Desc = "Release the power of ancestral blood to form a huge Blood Tide explosion, destroying everything within two blocks and making the survivors Bleeding. Only the original Kindred can be cast.",
			MinCost = 100, MaxCost = 1000, BaseDamage = 200, BaseDamageMin = 180, BaseDamageMax = 220, AP = 6, Fatigue = 60
		}
	},

	// --- Hunger (per-Kindred) ---
	// Only lesser Kindred (rank >= 2) hunger; Remilia is exempt. Sated by battle (kills / bleeding
	// enemies / Blood Bags / Vampire Fork). Mood and HP-loss penalties are intentionally NOT applied,
	// leaving room for a deliberate "blood-frenzy" playstyle.
	HungerMax = 100,
	HungerStart = 0,
	// Daily hunger by generation (higher generations hunger LESS): 2代 12, 3-4代 10, 5代及以后 8.
	HungerPerDayGen2 = 8,
	HungerPerDayGen34 = 6,
	HungerPerDayGen5plus = 5,
	HungerPerDayMin = 1,
	// Each living HEALTHY (< 重度 / <50) next-generation Kindred lowers the sire's daily hunger by this.
	HungerSireReduction = 1,
	// Each next-generation Kindred in Blood-Frenzy state (>= HungerFrenzyAt) instead ADDS this to the
	// sire's daily hunger; 重度渴血症 (50-70) childer give neither relief nor penalty.
	HungerFrenzyChildPenalty = 2,
	HungerPerKill = 5,               // Hunger sated for all lesser Kindred per enemy killed
	HungerPerBleedingEnemyTurn = 1,  // Hunger sated for all lesser Kindred per bleeding unit turn
	// State thresholds: <30 饱足 / 30-50 渴血症 / 50-70 重度渴血症 / 70-90 血狂 / 90+ 重度血狂.
	HungerSatedBelow = 30,
	HungerSevereAt = 50,
	HungerFrenzyAt = 70,
	HungerSevereFrenzyAt = 90,
	HungerStarving = 70,             // kept for responsibility.nut (== 血狂 threshold)
	// Combat effects by state (melee skill / melee-damage-mult):
	HungerSatedMeleeSkill = 3,                // 饱足 <30: +5 技能
	HungerSatedMeleeDamageMult = 1.03,        // 饱足 <30: +5% 近战伤害
	HungerHungryMeleeDamageMult = 1.06,       // 渴血症 30-50: +10%
	HungerSevereMeleeSkill = -8,             // 重度渴血症及以上: -10 技能
	HungerSevereMeleeDamageMult = 1.10,       // 重度渴血症 50-70: +15%
	HungerFrenzyMeleeDamageMult = 1.15,       // 血狂 70-90: +25%
	HungerSevereFrenzyMeleeDamageMult = 1.20, // 重度血狂 90+: +30%
	// Frenzy (失控/AI takeover): eligible at >= HungerFrenzyAt (70). A higher-rank Kindred within
	// FrenzySuppressRange tiles suppresses it, UNLESS hunger >= HungerSevereFrenzyAt (90). First
	// Kindred never frenzies.
	FrenzyEffectScript = "scripts/skills/effects/remilia_frenzy_effect",
	FrenzySuppressRange = 1,
	// TEMP dev toggle: start every Kindred at max Hunger to test frenzy. OFF for normal play.
	DebugStartMaxHunger = false,

	// --- Kindred rank stat bonus (from the Remilia/Kindred trait) ---
	// Remilia herself uses FirstKindredStatBonusBase. Lesser Kindred use a flat all-stat curve:
	// rank 2 = +15, rank 3 = +10, rank 4 = +5, rank 5+ = +0.
	FirstKindredStatBonusBase = 10,
	// 受伤（致残）阈值 ×2 = 需要两倍比例的伤害才会致残。
	// 引擎判定：ThresholdToReceiveInjuryMult × 该致残项阈值 <= 伤害 / 最大生命。
	// 这个乘数在**防御方**身上，调高 = 更难受伤。第一血裔共用加成，全体血裔都有。
	KindredInjuryThresholdMult = 2.0,
	// 超凡存在：眩晕抗性 +100%。原版没有通用 stun threshold 属性，
	// 这里用独立抵抗投骰表达：50% 概率直接摆脱眩晕。
	KindredStunResistChance = 50,
	KindredStatBonusBase = 5,
	KindredStatBonusPerRank = 2,

	// --- Kindred turning / succession ---
	// How many living childer one Kindred may sire. A sired Kindred's rank = sire's rank + 1.
	FirstKindredMaxSired = 2,
	KindredMaxSired = 1,
	// "Embrace": the combat active that turns an adjacent friendly brother into a Kindred. It
	// spends EmbraceBloodCost from the pool (shortfall paid from the caster's Hitpoints).
	EmbraceScript = "scripts/skills/actives/remilia_embrace_skill",
	EmbraceAP = 6,
	EmbraceFatigue = 30,
	EmbraceBloodCost = 150,

	// --- Blood Bag ---
	// Consume any spawned corpse near you to create a fixed weak thrall. This intentionally avoids
	// the vanilla/Legends resurrection whitelist because many modded corpses are not resurrectable.
	BloodBagScript = "scripts/skills/actives/remilia_blood_bag_skill",
	BloodBagEffectScript = "scripts/skills/effects/remilia_blood_bag_effect",
	BloodBagThrallScript = "scripts/entity/tactical/enemies/zombie",
	BloodBagRange = 3,
	BloodBagAP = 4,
	BloodBagFatigue = 30,
	BloodBagHitpointCost = 20,
	BloodBagPerTurn = 4,            // pool gained at the start of each of the husk's turns
	// When combat ends, each Blood Bag still standing feeds the WHOLE coven: every living Kindred
	// loses this much Hunger per surviving Blood Bag (so a Kindred who landed no kills can still
	// be fed by the coven's husks).
	BloodBagHungerRelief = 2,

	// --- Vampire Fork ---
	// Lesser Kindred spend a fixed amount of blood to awaken short melee lifesteal.
	VampireForkScript = "scripts/skills/actives/remilia_vampire_fork_skill",
	VampireForkEffectScript = "scripts/skills/effects/remilia_vampire_fork_effect",
	VampireForkAP = 1,
	VampireForkFatigue = 5,
	VampireForkBloodCost = 75,
	VampireForkTurns = 2,
	VampireForkBleedDamage = 3,
	VampireForkBleedTurns = 2,
	VampireForkHungerReliefOnHit = 15,
	RedMoonArrivalParticleScale = 1.25,
	RedMoonArrivalParticleBrightness = 1.25,

	// --- Remilia origin ("Lone First Kindred": Remilia Scarlet) ---
	OriginScript = "scripts/scenarios/world/remilia_origin_scenario",
	OriginStartLevel = 4,            // the First Kindred begins seasoned, like Lone Wolf
	OriginStartPerkPoints = 3,       // total unspent perk points shown at campaign start
	OriginExtraPerkPoints = 0,       // legacy fallback: level 6 normally gives 5, plus 1 = 6
	OriginStartMoney = 0,
	OriginBackground = "remilia_elder_kindred_background",

	// Displayed name + title, set explicitly on the protagonist.
	OriginName = "Remilia",
	OriginTitle = "Mistress of the Scarlet Devil Mansion",
	// Random personality traits are disabled at start; the First Kindred instead gets exactly
	// these guaranteed traits (script paths). Night Owl (夜猫子) and Quick (迅捷) removed by
	// request - only Bright (聪慧) remains.
	OriginGuaranteedTraits = [],   // 聪慧/夜猫子/迅捷 均已移除；聪慧的经验增益已并入超凡存在
	// Custom bust skin (brushes/entity_remilia.brush). WORKING (2026-07-09) in tactical combat
	// and the character/inventory screen via the Valkyrie-style sprite swap in hooks/skin.nut. Not
	// shown on the world map (BB draws the whole party as one fixed icon there - no per-brother
	// bust exists to skin). Set false to fall back to her normal female appearance.
	SkinEnabled = true,
	// Hide the held weapon/shield while the bust skin is shown (like the Valkyries' HideWeapons),
	// so equipment doesn't float over the bust art.
	SkinHideWeapons = true,
	// Keep an almost invisible body copy so tactical hover/selection still has a hitbox.
	// The normal head layer stays hidden by default; some appearance mods can restore it as a human face.
	SkinHitboxAlpha = 1,
	SkinHeadHitboxAlpha = 0,
	// Background attribute BONUSES (added onto BB's rolled base) - tuned toward the target
	// starting line (~HP100, skills 50, defenses 50, fatigue 150, resolve 44, initiative 150).
	OriginBackgroundAttributes = {
		Hitpoints = 20, Bravery = -1, Stamina = 25, MeleeSkill = 0,
		RangedSkill = 5, MeleeDefense = 18, RangedDefense = 18, Initiative = 30
	},
	// Guaranteed attribute stars (talents, 1-3) for the First Kindred. Keys are Const.Attributes
	// names (Fatigue = max fatigue).
	// 【2026-07-28 用户定档】只留三颗三星，其余一律无星。
	// 蕾米莉亚：主动 / 生命 / 决心。没写进这张表的属性不会被授予任何星。
	// 注意 Fatigue 这个键在 Const.Attributes 里对应「最大疲劳」。
	OriginTalents = {
		Initiative = 3, Hitpoints = 3, Bravery = 3
	},
	// Standard Legends perks learned for free at campaign start.
	OriginFixedPerks = [],
	// Legends traits learned for free at campaign start. (种族·冠军 racial.champion 已按需移除：
	// 那是敌人级种族特质，玩家正常玩法也拿不到，留着与"Fight for yourself"理念不符。)
	OriginFixedTraits = [],
	// Legends perk groups always merged into Remilia's tree. Names are ::Const.Perks tree names;
	// any that don't exist in the active Legends/mod pack are skipped safely.
	GuaranteedPerkTrees = [],
	// Standard Legends perks always present in Remilia's tree (like the Valkyries' guaranteed
	// perks). Names are ::Legends.Perk consts; any that don't exist are skipped safely.
	// NOTE: use the exact Legends perk const names - e.g. Reach is "ReachAdvantage" in Legends;
	// a wrong name is silently skipped (that's why a "guaranteed" perk can fail to appear).
	GuaranteedPerks = [],
	// Perks removed after merging whole Legends trees. This keeps useful trees like CleaverTree
	// without letting Carnage/Bloodbath back in through that group.
	ExcludedPerks = [],
	// Perk groups stripped from Remilia's default tree entirely. 徒手(FistsTree) 对她无意义
	// —— 她靠血术徒手作战，而非原版空手武器，故移除该技能组。
	RemovedPerkTrees = [],

	// --- (legacy) per-character blood; kept only so old calls don't break, no longer the resource ---
	BloodMax = 100,
	BloodStart = 50,

	// --- 队伍强度折算：两姐妹各按几个人计 ---
	// 原版按 **强度**（不是人数）决定敌人规模：合约与事件的 getScaledDifficultyMult() 读
	// getPlayer().getStrength()，再乘进 spawnEntity 的预算。曲线次线性（指数 0.89）、上限 5.0。
	// 实装在 remilia/hooks/party_strength.nut，按队伍人均强度换算，不依赖任何硬编码常量。
	// 2026-07-28 用户定档：两人各按 3 人算，全局难度随之提高是有意为之。
	SisterStrengthEnabled = true,
	SisterStrengthMen = 3,

	// --- Kindred-Hunters (a vampire-hunter order that stalks the coven) ---
	// While enabled, a hunting party is spawned near the coven roughly every HunterSpawnIntervalDays
	// and pursues the player across the world map until it catches you or you destroy it. Only ONE
	// hunt exists at a time - a fresh one is sent only after the previous is wiped out (and the
	// interval has elapsed). The party is a re-themed band of elite humans (a "witch-hunter order"),
	// spawned under a player-hostile faction so it engages you. Party size scales with the coven:
	// bigger and elder-led covens draw a larger hunt. (Phase 2 will gate this behind a destroyable
	// Hunter Lodge; for now it spawns on the timer alone.)
	HunterEnabled = true,
	HunterSpawnIntervalDays = 14,     // send a fresh hunt at most this often (days)
	HunterTestFastStart = false,      // first daily tick only raises the lodge; hunts follow the normal interval
	HunterTestBypassLodge = false,    // true tests the chase party directly; false tests the lodge gate
	HunterSpeedMult = 1.10,           // hunter parties try to move at 110% of the player world speed
	HunterSpawnDistanceMin = 8,       // hunt spawn distance from lodge/player
	HunterSpawnDistanceMax = 12,
	HunterFaction = "Bandits",        // Const.FactionType key used for hostility (bandits hunt the player)
	HunterName = "Blood Hunters",   // party name shown on the world map
	HunterMaxTroops = 12,             // hard cap on party size, so scaling can't run away
	HunterChampionEveryMen = 6,       // one champion per this many effective player roster men
	HunterChampionVariant = 1,        // non-zero Variant is treated as a vanilla champion/miniboss
	HunterChampionPriority = ["Swordmaster", "HedgeKnight", "BountyHunter", "MasterArcher", "Sergeant", "Arbalester"],
	// Eldership reference: a coven's strength tier = max(0, HunterEldershipRef - lowestKindredRank).
	// The First Kindred is rank 1, so a coven led by her gives the biggest tier (=HunterEldershipRef-1).
	HunterEldershipRef = 5,
	// Composition. For each line, count = round(Base + PerKindred*covenSize + PerRank*eldershipTier),
	// floored at 0. Troop keys must exist under Const.World.Spawn.Troops (verified against Legends).
	// Troop keys must be self-equipping vanilla types (they equip via their EntityType.Script at
	// combat spawn). Do NOT use troops that rely on spawn-table outfit assignment (e.g. some
	// Legend* types): added directly they spawn weaponless and crash the enemy riposte AI
	// ("index 'getDamage' does not exist" -> combat soft-locks). These six are battle-tested vanilla.
	HunterRoster = [
		{ Troop = "Swordmaster",  Base = 0, PerKindred = 0.1, PerRank = 0.3 },
		{ Troop = "BountyHunter", Base = 1, PerKindred = 0.3, PerRank = 0.0 },
		{ Troop = "HedgeKnight",  Base = 1, PerKindred = 0.2, PerRank = 0.1 },
		{ Troop = "Sergeant",     Base = 1, PerKindred = 0.2, PerRank = 0.0 },
		{ Troop = "MasterArcher", Base = 0, PerKindred = 0.2, PerRank = 0.0 },
		{ Troop = "Arbalester",   Base = 1, PerKindred = 0.1, PerRank = 0.0 }
	],

	// --- Hunter Lodge (Phase 2): the destroyable SOURCE of the hunts ---
	// A camp is placed on the map (revealed) once the coven draws notice. While it stands, the
	// Kindred-Hunts keep coming; destroy it and the hunts end for good. We reuse the vanilla bandit
	// camp location (map icon, garrison, loot, tactical map, all outfit-safe) re-themed as the
	// "Hunter Lodge". Set HunterLodgeEnabled = false to fall back to Phase-1 behaviour (timer only).
	HunterLodgeEnabled = true,
	HunterLodgeScript = "scripts/entity/world/locations/bandit_camp_location",
	HunterLodgeName = "Blood Hunters stronghold",
	HunterLodgeDistanceMin = 14,      // tiles from the player when first placed
	HunterLodgeDistanceMax = 28,
	// Garrison: fixed elite-human roster built from the hunter-party roster. The lodge fields below
	// are kept as fallback metadata, but the actual garrison is HunterLodgeTroopMult times the hunt.
	HunterLodgeDefenders = "Noble",   // Const.World.Spawn.<key> for the garrison (elite humans)
	HunterLodgeResourcesBase = 220,   // base garrison strength budget
	HunterLodgeResourcesPerKindred = 60,  // + per living Kindred
	HunterLodgeResourcesPerRank = 35, // + per eldership tier (First-Kindred-led coven = toughest)
	HunterLodgeTroopMult = 2,         // lodge garrison size = hunter party size times this
	HunterLodgeChampionMult = 2,      // lodge champion count = hunter party champion count times this
	// Respawn: after the lodge is razed, a new one rises HunterLodgeRespawnCooldownDays later, and
	// each successive lodge's garrison budget is multiplied by HunterLodgeStrengthMult (compounding:
	// 1x, 2x, 4x ...), capped at HunterLodgeStrengthMaxMult so it can't grow unbeatable. Set
	// HunterLodgeRespawn = false for a single, final lodge (destroy it once and the hunts end).
	HunterLodgeRespawn = true,
	HunterLodgeRespawnCooldownDays = 45,
	HunterLodgeStrengthMult = 1.5,    // each new lodge is this many times tougher than the last
	HunterLodgeStrengthMaxMult = 3.0, // ceiling on the compounding multiplier

	// --- Finsterfang of Rosenberg (legendary Fencing Sword; item at
	// scripts/items/weapons/remilia_finsterfang, repair handled on kill by the Kindred trait) ---
	FinsterfangRepairPercent = 10,    // % of max durability restored on each kill with the sword
	// The Rosenberg Clan Ruin Castle: a one-per-campaign, revealed location (Kindred origins only)
	// held by an elite human order. Clear it once and Finsterfang drops as loot; it never respawns.
	// Reuses the vanilla bandit camp location (map icon/garrison/loot), re-themed and flagged.
	RosenbergEnabled = true,
	RosenbergScript = "scripts/entity/world/locations/bandit_camp_location",
	RosenbergName = "Rosenberg Clan Ruined Fortress",
	RosenbergFaction = "Bandits",     // Const.FactionType key (hostility so it is attackable)
	RosenbergDefenders = "Noble",     // Const.World.Spawn.<key> garrison (elite humans)
	RosenbergResources = 320,         // moderate fixed garrison budget
	RosenbergDistanceMin = 8,         // tiles from the player when first placed
	RosenbergDistanceMax = 20,
	// DEBUG: drop a Finsterfang into the First Kindred's stash at campaign start, to test the sword
	// before the Rosenberg Ruin Castle that awards it is built. OFF now that the castle awards it.
	DebugGrantFinsterfang = false,

	// TEMPORARY dev toggle: give every starting company member the Remilia trait on a new
	// campaign, so lifesteal is testable before the proper Remilia origin exists.
	// OFF now that the "First Kindred" origin is the intended play path.
	DebugGrantToStartingCompany = false,

	// TEMPORARY dev toggle: spawn a weak enemy party next to you at the start of a new campaign
	// so you can immediately test combat. OFF: the party it glued to the player at world load was
	// blocking world-map movement until the character screen forced a world-state refresh.
	DebugSpawnEnemiesAtStart = false,
	DebugEnemyResources = 40,   // party strength (lower = smaller/weaker fight)
};
