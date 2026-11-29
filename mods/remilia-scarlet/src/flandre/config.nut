// 芙兰朵露（二小姐）集中配置。
//
// 命名空间独立于 ::Remilia：所有数值、ID、素材名都放在这里，避免与大小姐互相污染。
// 红魔馆共享的世界系统（猎血者、罗森堡废堡）仍然调用 ::Remilia 的对应函数。

::Flandre.Config <- {
	// ---- 身份 ----
	TraitID = "trait.flandre",
	SkinID = "flandre",                       // 写进 actor flag "remilia.skin" 的值
	SkinBrushName = "bust_flandre_p1_skin",   // 一阶段战场立绘的 brush 资源名

	// 入队时写死的姓名与称号
	Name = "Flandre",
	Title = "The Devil's Sister",

	// 角色背景。setStartValuesEx() 需要它来生成外观数据，缺了会导致无头像 + onHired 抛异常。
	Background = "flandre_scarlet_background",

	// ---- 固定属性（第一批：入队时直接写死，不走 BB 的随机 roll）----
	// 这里是最终面板值，不是加成值。裸装状态下生命上限会抬到 925。
	// 这里写的是**基础值**（直接写进 baseProperties）。
	// 最终面板 = 基础值 + 第一血裔加成（全属性 +10，主动另外再 +5）。
	// 所以下面的数字都已经按目标面板倒推过：
	//   生命 150+10=160   疲劳 160+10=170   决心 50+10=60   主动 135+10+5=150
	//   近战 50+10=60     远程 10+10=20     双防 5+10=15
	Attributes = {
		Hitpoints = 150,        // -> 面板 160
		Stamina = 160,          // -> 面板 170（显示为「疲劳」）
		Bravery = 50,           // -> 面板 60（显示为「决心」）
		Initiative = 135,       // -> 面板 150（+10 全属性，再 +5 初代专属）
		MeleeSkill = 50,        // -> 面板 60
		RangedSkill = 10,       // -> 面板 20
		MeleeDefense = 5,       // -> 面板 15
		RangedDefense = 5       // -> 面板 15
	},

	// 「第一血裔」的共用加成 —— 与大小姐**完全一致**，不再有芙兰专属的加成数值。
	// 全属性 +10；另外初代专属：疲劳恢复 +3、主动 +5、伤害 +5%、经验 +5%、免疫夜晚 debuff。
	// 姐妹各自的独有能力（大小姐：威严之姿/血裔军势/血池/血潮；
	// 二小姐：永远自信/掌中的破坏者）都不放在这个加成表里。
	TraitAllStats = 10,
	TraitFatigueRecovery = 3,
	TraitInitiative = 5,
	TraitDamageMult = 1.05,
	TraitXPMult = 1.05,
	// 受伤（致残）阈值 ×2 = 需要两倍比例的伤害才会致残。
	// 引擎判定：ThresholdToReceiveInjuryMult × 该致残项阈值 <= 伤害 / 最大生命。
	// 这个乘数在**防御方**身上，调高 = 更难受伤。
	TraitInjuryThresholdMult = 2.0,
	// 超凡存在：眩晕抗性 +100%。原版没有通用 stun threshold 属性，
	// 这里用独立抵抗投骰表达：50% 概率直接摆脱眩晕。
	TraitStunResistChance = 50,

	// 【2026-07-28 用户定档】只留三颗三星，其余一律无星。
	// 芙兰朵露：近战技能 / 远程技能 / 生命。没写进这张表的属性不会被授予任何星。
	//
	// 不要在调用 setTalents 之后再调 fillTalentValues()——它会在「值为 0 的槽位」里
	// 找三个来填，八个槽都非 0 时会死循环（见冷启动文档 §5.17）。
	Talents = {
		MeleeSkill = 3,
		RangedSkill = 3,
		Hitpoints = 3
	},

	StartLevel = 4,
	StartPerkPoints = 3,

	// ---- 入队事件 ----
	// 与大小姐的入队事件完全独立，互不要求，各自只触发一次。
	JoinEventDoneFlag = "flandre.join_event_done",
	JoinEventScript = "scripts/events/events/flandre_join_event",
	// 测试配置：高优先级 + 零冷却，方便新档快速验证。正式版要调回正常概率。
	JoinEventScore = 1000000,
	JoinEventCooldown = 0.0,

	// ---- 禁忌的毁灭冲动（裸装总开关）----
	ImpulseArmorMax = 0,              // 头+身护甲最大值之和 <= 此值算无甲
	ImpulseEffectID = "effects.flandre_impulse",
	ImpulseEffectScript = "scripts/skills/effects/flandre_impulse_effect",
	ImpulseHitpointsMult = 5.0,
	// BB 公式：getHitpointsMax() = floor(Hitpoints × HitpointsMult)，固定值在**乘之前**加。
	// 目标：面板 160 → 裸装 925，反推 (160 + 25) × 5.0 = 925。
	ImpulseHitpointsFlat = 25,
	ImpulseActionPointBonus = 3,
	ImpulseLifesteal = 0.50,          // 裸装：造成生命伤害的 50% 吸血

	// ---- 濒死反应（保命）----
	ReactionEffectID = "effects.flandre_reaction",
	ReactionEffectScript = "scripts/skills/effects/flandre_reaction_effect",
	// 生命 <= 此比例时触发。触发时若还在一阶段会直接跳到二阶段（见 reaction.nut），
	// 二阶段用的就是金眼立绘 bust_flandre_p2_skin —— 芙兰不需要单独的一阶段金眼资源。
	ReactionThreshold = 0.30,
	ReactionActionPointBonus = 6,
	ReactionInitiativeMult = 2.00,    // 主动 +100%
	ReactionFatigueRecoveryBonus = 30,
	ReactionLifesteal = 1.00,         // 濒死：全额吸血

	// ---- 掌中的破坏者（专属饥渴）----
	DestroyerEffectID = "effects.flandre_destroyer",
	DestroyerEffectScript = "scripts/skills/effects/flandre_destroyer_effect",
	DestroyerFlag = "flandre.days_since_kill",
	DestroyerDays = 7,                // 连续这么多天无击杀则触发
	DestroyerHitpointsMult = 0.80,    // 最大生命 -20%
	DestroyerInitiativeMult = 1.10,   // 主动 +10%
	DestroyerMeleeMult = 1.10,        // 近战 +10%

	// ---- 折反射（反击）----
	RefractionEffectID = "effects.flandre_refraction",
	RefractionEffectScript = "scripts/skills/effects/flandre_refraction_effect",
	RefractionTurns = 2,

	// ---- 阶段 ----
	PhaseTwoKills = 3,                // 进入二阶段需要的本场击杀数
	PhaseTwoMeleeBonus = 10,
	PhaseTwoFatigueRecovery = 10,
	PhaseTwoInitiative = 20,
	PhaseTwoActionPoints = 1,
	SkinBrushNameP2 = "bust_flandre_p2_skin",
	// 金眼立绘：**只有濒死反应触发时**才换上。
	// 靠击杀数进入二阶段用的仍是普通的 bust_flandre_p2_skin。
	// 芙兰没有一阶段金眼——濒死反应本来就会把她直接推进二阶段。
	SkinBrushNameG2 = "bust_flandre_g2_skin",

	// ---- 流血与致残（全技能翻倍）----
	BleedTurns = 3,                   // 全技能统一 3 回合
	BleedDamage = 6,                  // 大小姐普通血术是 3
	BleedDamageBig = 16,              // 大小姐红月降临是 8
	// InjuryThresholdMult 越低越容易致残。0.5 = 致残判定翻倍。
	InjuryThresholdMult = 0.5,
	InjuryThresholdMultGuaranteed = 0.001,   // U.N.Owen：必定致残

	// ---- 伤害成长（照搬大小姐 arts.nut 的三条通道，数值独立）----
	// Legends damage profile: keep Vanilla 2.0 triggers/mechanics, raise damage growth only.
	//
	// 最终伤害 = roll(DamageMin..DamageMax)
	//            + 主动值溢出加成
	//            × 等级倍率 × 属性溢出倍率
	//
	// 与大小姐的差别：她按月相还有一层倍率，芙兰改成按阶段（二阶段 +25%）。
	DamageLevelRate = 0.050,          // 每级 +5%（1-10 级全额，11-19 半额，20-50 四分之一，51+ 八分之一）
	StatOverflowThreshold = 120,      // 近战/远程技能超过这个值开始转化为伤害
	StatOverflowPerPercent = 2,       // 每溢出 2 点 = +1%
	StatOverflowMaxPercent = 50,      // 最多 +50%
	InitiativeThreshold = 120,        // 主动值超过这个值开始转化为固定伤害
	InitiativePerDamage = 25,         // 每 25 点主动 = +1 点伤害
	InitiativeMaxDamage = 12,         // 最多 +12 点
	PhaseTwoDamageMult = 1.25,        // 二阶段伤害倍率（+25%）

	// ---- 破甲 / 穿甲 ----
	//
	// ArmorMult  = 对护甲造成的伤害倍率（原版说的「破甲」，写进 HitInfo.DamageArmor）
	// DirectMult = 绕过护甲直接打生命的比例（原版说的「穿甲」，写进 HitInfo.DamageDirect）
	//
	// 【2026-07-28 重新定档】原先 50%/25% 实测过低：四重存在对 60 甲开始生命伤害归零，
	// 吸血鬼突袭对 30 甲就归零——比原版匕首（破甲 60%）还差，与「破坏一切」的定位相反。
	//
	// 现在按「高倍率破甲 + 保留穿甲」定位：护甲被迅速打光，同时永远有一条直伤下限。
	// 关键机制（见冷启动文档 §5.31）：**只要这一击的 DamageArmor 打光了护甲，
	// 非穿甲那部分伤害就会解锁**，所以把破甲堆高是严格有收益的，不会反噬。
	//
	//   默认（禁果 / 地狱犬之剪 / 四重存在 / U.N.Owen）  破 200% / 穿 40%
	//   吸血鬼突袭（借姐姐的技能）                      破 100% / 穿 0%
	//   莱瓦汀（专职剥甲）                              破 300% / 穿 20%
	//
	// 实测对照（生命伤害，护甲 0/30/60/100/150）：
	//   地狱犬 45   45 / 18 / 18 / 17 / 12     （原版战锤 35 是 35/18/18/15/10）
	//   莱瓦汀 70   70 / 40 / 14 / 14 / 14     （并一击剥掉最多 210 点护甲）
	//   四重 20×4   四段合计：60甲→54，100甲→36，150甲→14，且四段打完护甲必归零
	DefaultArmorMult = 2.00,
	DefaultDirectMult = 0.40,
	// 芙兰自己的血术（吸血鬼突袭与必中 U.N.Owen 除外）额外 +10 命中。
	BloodArtHitChanceBonus = 10,

	// ---- 技能表 ----
	// Shape: random_target / self_buff / random_line / leap_aoe / target_aoe / self_aoe / target
	//
	// Damage 是基准值；DamageMin / DamageMax 是实际 roll 的区间，定档 ±45%
	// （原版武器约 ±25~30%，芙兰刻意更赌）。唯一例外是 U.N.Owen，固定伤害不设区间。
	// Ranged = true 的技能用远程技能算命中率，其余用近战。
	// AlwaysHits = true 表示不做命中判定（只有 U.N.Owen）。
	Skills = {
		ForbiddenFruit = {
			Script = "scripts/skills/actives/flandre_forbidden_fruit_skill", Order = 201,
			Name = "Forbidden Fruit", Shape = "random_target", Range = 5, Phase = 0,
			Icon = "skills/flandre_forbidden_fruit.png", IconDisabled = "skills/flandre_forbidden_fruit_sw.png",
			Damage = 35, DamageMin = 19, DamageMax = 51, AP = 3, Fatigue = 8, Bleed = 6,
			HitsAllies = true, Ranged = true,
			Desc = "Pluck a fruit that should not exist and hurl it at a random target.\n\nA ranged attack against a random single target. [color=#bf3131]The target is chosen at random and may be an ally.[/color] Uses the ranged hit chance and can inflict bleeding and injuries."
		},
		Refraction = {
			Script = "scripts/skills/actives/flandre_refraction_skill", Order = 202,
			Name = "Refraction", Shape = "self_buff", Phase = 0,
			Icon = "skills/flandre_refraction.png", IconDisabled = "skills/flandre_refraction_sw.png",
			// 【AP 2->3、疲劳 8->10，2026-07-28】原值太便宜，开一次几乎不占回合。
			Damage = 0, AP = 3, Fatigue = 10, Bleed = 0,
			Desc = "Reflect everything aimed at her back exactly as it came.\n\nLasts 2 turns: [color=#1e468f]counterattacks whenever she is attacked[/color], whether the attack hits or misses. Unlike the standard Riposte, this counterattack uses Cerberus Scissors, striking a 2-tile line and potentially harming allies."
		},
		Cerberus = {
			Script = "scripts/skills/actives/flandre_cerberus_skill", Order = 203,
			Name = "Cerberus Scissors", Shape = "random_line", Range = 1, Length = 2, Phase = 0,
			Icon = "skills/flandre_cerberus.png", IconDisabled = "skills/flandre_cerberus_sw.png",
			Damage = 65, DamageMin = 36, DamageMax = 94, AP = 4, Fatigue = 15, Bleed = 6, HitsAllies = true,
			Desc = "One cut severs both front and back.\n\nA melee attack against a random single target that [color=#bf3131]pierces a 2-tile line[/color], hitting the target and the tile directly behind it. [color=#bf3131]Allies can be caught in the attack.[/color] Each target makes a separate hit roll; the attack can inflict bleeding and injuries."
		},
		BloodBat = {
			Script = "scripts/skills/actives/flandre_blood_bat_skill", Order = 204,
			Name = "Vampire Raid", Shape = "leap_aoe", Range = 6, Radius = 1, Phase = 1,
			Icon = "skills/remilia_blood_bat.png", IconDisabled = "skills/remilia_blood_bat_sw.png",
			Damage = 36, DamageMin = 20, DamageMax = 52, AP = 4, Fatigue = 18, Bleed = 6,
			// 借姐姐的技能，不带芙兰自己的高破甲与穿甲加成。
			ArmorMult = 1.00, DirectMult = 0.00,
			Desc = "Night scatters into bats, then closes around her prey once more.\n\nTeleport to the chosen tile, damaging and bleeding enemies around the landing point. This technique was taught by her sister and does not use Flandre's own armor damage or armor penetration bonuses."
		},
		FourOfAKind = {
			Script = "scripts/skills/actives/flandre_four_of_a_kind_skill", Order = 205,
			Name = "Four of a Kind", Shape = "target_aoe", Range = 5, Radius = 2, Hits = 4, Phase = 1,
			Icon = "skills/flandre_four_of_a_kind.png", IconDisabled = "skills/flandre_four_of_a_kind_sw.png",
			Damage = 30, DamageMin = 17, DamageMax = 44, AP = 5, Fatigue = 25, Bleed = 6, Ranged = true, HitsAllies = true,
			Desc = "Four of her appear in the same place at once.\n\nMake [color=#bf3131]four random single-target attacks[/color] within the chosen area. Each hit chooses one unit independently, can strike an ally, and rolls its own accuracy, damage, bleeding, and injury check."
		},
		Laevatein = {
			Script = "scripts/skills/actives/flandre_laevatein_skill", Order = 206,
		Name = "Laevatein", Shape = "self_aoe", Radius = 2, Phase = 1,
			Icon = "skills/flandre_laevatein.png", IconDisabled = "skills/flandre_laevatein_sw.png",
			Damage = 100, DamageMin = 55, DamageMax = 145, AP = 5, Fatigue = 30, Bleed = 16, HitsAllies = true,
			// 专职剥甲：护甲伤害三倍，一击基本剥光；穿甲压低但不归零
			ArmorMult = 3.00, DirectMult = 0.20,
		Desc = "Her burning blade sweeps in a wide arc, sparing neither friend nor foe.\n\nDeals heavy damage to [color=#bf3131]all units[/color] within 2 tiles, including allies. [color=#bf3131]Armor damage is tripled[/color], often stripping armor in one blow. Inflicts heavy bleeding and makes an injury check."
		},
		UNOwen = {
			Script = "scripts/skills/actives/flandre_un_owen_skill", Order = 207,
			// 【MaxUses 4 -> 2，2026-07-28 平衡】它是全 mod 单项最超标的技能：必中绕过了原版
			// 最重要的平衡旋钮（命中率），必定致残绕过了第二重要的（致残阈值），而濒死反应的
			// 追击还让每次施放等效翻倍。保留「必中 + 必定致残」的设定感，只降频次。
			// 详见 文档\强度评估_20260728.md
			Name = "U.N. Owen Was Her?", Shape = "target", Range = 5, Phase = 1, MaxUses = 2,
			Icon = "skills/flandre_un_owen.png", IconDisabled = "skills/flandre_un_owen_sw.png",
			// 唯一不设区间、也唯一不做命中判定的技能
			Damage = 220, AP = 7, Fatigue = 50, Bleed = 16, AlwaysHits = true, Ranged = true,
			Desc = "Here she comes."
		}
	},

	// ---- 夜晚事件 ----
	NightEventCooldownDays = 30,
	NightEventLastDayFlag = "flandre.night_event_last_day",
	CalmNightScript = "scripts/events/events/flandre_calm_night_event",
	HuntNightScript = "scripts/events/events/flandre_hunt_night_event",
	CalmNightHitpointsGain = 2,       // 永久生命上限 +2
	CalmNightFatigueGain = 1          // 永久疲劳上限 +1
};

::Flandre.log("config loaded");
