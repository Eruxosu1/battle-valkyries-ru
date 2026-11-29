// 芙兰朵露的角色背景。
//
// 这个文件是必需的，不是可选装饰：BB 的 setStartValuesEx() 靠背景来生成角色的
// 脸/发/体型/称号与外观数据。缺了它，角色会是「无外观」状态——头像显示成默认裸体，
// 而且 onHired() 会在残缺角色上抛异常，导致入队选项点了没反应。
//
// 属性这里只给一个兜底范围；真正的固定面板值由 core.nut 的 applyFixedAttributes()
// 在入队时直接写死覆盖。
this.flandre_scarlet_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},

	function create()
	{
		this.character_background.create();

		this.m.ID = "background.flandre_scarlet";
		this.m.Name = "The Devil's Sister";
		this.m.Icon = "ui/backgrounds/flandre_scarlet.png";
		this.m.HiringCost = 0;
		this.m.DailyCost = 0;
		this.m.DailyCostMult = 1.0;
		this.m.Level = ::Flandre.Config.StartLevel;
		this.m.IsCombatBackground = true;
		this.m.Names = ["Flandre"];
		this.m.LastNames = ["Scarlet"];
		this.m.Titles = ["The Devil's Sister"];
		this.m.ExcludedTalents = [];

		// 外观配置。每一项单独 try/catch —— 原版 BB 的 Const.Faces 只有
		// AllMale / Barber / SmartMale / SouthernMale / WildMale，**没有 PrettyFemale**
		// （那是 Legends 才有的常量）。直接写会抛 "the index 'PrettyFemale' does not exist"，
		// 导致 create() 从那一行开始中断，后面的 Hairs/Bodies/BackgroundType 全都不会被赋值。
		// 2026-07-27 实测踩过；大小姐的背景文件里也有同样的写法，同样会中断。
		//
		// 芙兰的脸和身体最终都被自定义立绘（bust_flandre_*）盖住，所以这里取不到女性脸池
		// 并不影响观感；关键是保证 create() 能跑完，不要把后面的设置一起带崩。
		// 【必须设 Faces 2026-07-28】原来这里根本没给 m.Faces，结果角色没有 head 精灵贴图。
		// 活着时看不出来（脸被自定义立绘盖住），但**一死就崩**：
		//   human.nut::generateCorpse 第 395 行读 sprite_head.getBrush().Name，
		//   没有贴图时 getBrush() 返回空对象 -> "the index 'Name' does not exist" -> 游戏崩溃。
		// 原版 Const.Faces 只有 AllMale / Barber / SmartMale / SouthernMale / WildMale，
		// 没有女性脸池；反正会被立绘盖住，取哪个都行，关键是必须有。
		try { this.m.Faces = this.Const.Faces.AllMale; } catch (e) {}
		try { this.m.Hairs = this.Const.Hair.AllFemale; } catch (e) {}
		try { this.m.HairColors = this.Const.HairColors.All; } catch (e) {}
		this.m.Beards = null;
		this.m.BeardChance = 0;
		try { this.m.Bodies = this.Const.Bodies.NorthernFemale; } catch (e) {}
		try { this.m.BackgroundType = this.Const.BackgroundType.Female; } catch (e) {}
	}

	function onCombatStarted()
	{
		local actor = this.getContainer().getActor();
		actor.m.Sound[this.Const.Sound.ActorEvent.NoDamageReceived] = [
			"sounds/humans/remilia/remilia_light01.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.DamageReceived] = [
			"sounds/humans/remilia/remilia_pain01.wav",
			"sounds/humans/remilia/remilia_pain02.wav",
			"sounds/humans/remilia/remilia_pain03.wav",
			"sounds/humans/remilia/remilia_pain04.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Death] = [
			"sounds/humans/remilia/remilia_death01.wav",
			"sounds/humans/remilia/remilia_death02.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Fatigue] = [
			"sounds/humans/remilia/remilia_fatigue01.wav",
			"sounds/humans/remilia/remilia_fatigue02.wav",
			"sounds/humans/remilia/remilia_fatigue03.wav",
			"sounds/humans/remilia/remilia_fatigue04.wav",
			"sounds/humans/remilia/remilia_fatigue05.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Flee] = [
			"sounds/humans/remilia/remilia_flee01.wav",
			"sounds/humans/remilia/remilia_flee02.wav",
			"sounds/humans/remilia/remilia_flee03.wav",
			"sounds/humans/remilia/remilia_flee04.wav",
			"sounds/humans/remilia/remilia_flee05.wav",
			"sounds/humans/remilia/remilia_flee06.wav"
		];
	}

	function onBuildDescription()
	{
		return "Flandre Scarlet, the resident of the basement of Scarlet Devil Mansion, the sister of Remilia. She possesses the ability to \"destroy everything\" and has been imprisoned by her sister for 495 years. Now she came out - not for revenge, but just to see with her own eyes what those things that \"break at the first touch\" look like.";
	}

	// 兜底范围而已，实际面板由 applyFixedAttributes() 写死。
	function onChangeAttributes()
	{
		local a = ::Flandre.Config.Attributes;

		return {
			Hitpoints     = [a.Hitpoints, a.Hitpoints],
			Bravery       = [a.Bravery, a.Bravery],
			Stamina       = [a.Stamina, a.Stamina],
			MeleeSkill    = [a.MeleeSkill, a.MeleeSkill],
			RangedSkill   = [a.RangedSkill, a.RangedSkill],
			MeleeDefense  = [a.MeleeDefense, a.MeleeDefense],
			RangedDefense = [a.RangedDefense, a.RangedDefense],
			Initiative    = [a.Initiative, a.Initiative]
		};
	}
});
