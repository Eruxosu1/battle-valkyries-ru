// 折反射的反击链。
//
// 与原版反击的区别：原版是「敌人未命中才反击」，折反射是「只要被攻击就反击」，
// 无论对方是否命中。反击内容是地狱犬之剪——所以反击同样贯穿 2 格且会误伤友军。
//
// 递归保护（三条硬规则）：
//   1. 反击中不再触发反击（同一次被攻击只反击一次）
//   2. 反击不触发追击
//   3. 追击不触发反击
// 这三条缺任何一条都会死循环：芙兰反击 → 打到敌人 → 敌人的反击类效果 → 再打芙兰 → …

// 注意：IsCountering 与 IsFollowUp 都在 flandre/reaction.nut 里声明，那个文件先加载。
// 这里不能再用 <- 重复声明，否则会覆盖掉运行中的状态。

::Flandre.hasRefraction <- function( _actor )
{
	if (_actor == null) return false;
	try { return _actor.getSkills().hasSkill(::Flandre.Config.RefractionEffectID); }
	catch (e) { return false; }
};

// 反击的全部前置条件。**调度前和真正执行前各查一遍**——延迟这一段时间里
// 双方都可能已经死了、被击退出射程、或者裸装状态被打断。
::Flandre.counterAllowed <- function( _defender, _attacker )
{
	if (::Flandre.IsCountering) return false;  // 规则 1
	if (::Flandre.IsFollowUp) return false;    // 规则 3

	if (_defender == null || _attacker == null) return false;
	if (!::Flandre.isFlandreActor(_defender)) return false;
	if (!::Flandre.hasRefraction(_defender)) return false;

	// 裸装才有专属能力，折反射也不例外
	try { if (!::Flandre.isImpulseActive(_defender)) return false; } catch (e) { return false; }

	try
	{
		if (!_defender.isAlive() || _defender.isDying() || !_defender.isPlacedOnMap()) return false;
		if (!_attacker.isAlive() || _attacker.isDying() || !_attacker.isPlacedOnMap()) return false;
	}
	catch (e) { return false; }

	// 地狱犬之剪是近战，够不着就不反击
	local spec = ::Flandre.Config.Skills.Cerberus;
	try
	{
		if (_defender.getTile().getDistanceTo(_attacker.getTile()) > spec.Range) return false;
	}
	catch (e) { return false; }

	return true;
};

// 从 actor.onAttacked 调用。**只负责排期，绝对不能在这里直接打伤害。**
//
// 【2026-07-28 修复：反击打死攻击者会崩游戏】
// onAttacked 是在攻击者的 skill.attackEntity() **中途**被调用的（掷命中骰之前）。
// 如果在那里同步反击并把攻击者打死，控制权回到 attackEntity 之后，它会继续用
// 一个已经不在场上的实体：
//   命中分支 → this.getContainer().setBusy(true)      → the index 'setBusy' does not exist
//   未命中分支 → _user.getTile().getDistanceTo(...)   → NATIVE 崩溃，游戏直接退出
// 实测日志：敌人「挥砍」→ 我们反击 →「强盗掠夺者死了」→ A critical exception occured。
//
// 原版自己的还击也不是同步执行的：actor.nut::onMissed 是
//   Time.scheduleEvent(TimeUnit.Virtual, Const.Combat.RiposteDelay, onRiposte, info)
// 大小姐的「威严之姿」反击同样照此实现（remilia_pride_skill.nut），所以她从没崩过。
// 这里对齐同一套做法：排到攻击结算之后再打，顺带让敌人的攻击动画先播完。
::Flandre.tryCounter <- function( _defender, _attacker )
{
	if (!::Flandre.counterAllowed(_defender, _attacker)) return;

	try
	{
		::Time.scheduleEvent(::TimeUnit.Virtual, ::Const.Combat.RiposteDelay, ::Flandre.executeCounter, {
			Defender = _defender,
			Attacker = _attacker
		});
	}
	catch (e) { ::Flandre.log("counter schedule error: " + e); }
};

// 排期到点后真正执行。此时已经脱离攻击者的调用栈，打死谁都不会再影响它。
::Flandre.executeCounter <- function( _info )
{
	if (_info == null) return;

	local defender = null;
	local attacker = null;
	try { defender = _info.Defender; attacker = _info.Attacker; }
	catch (e) { return; }

	// 全部条件重查一遍，不要相信排期时的判断
	if (!::Flandre.counterAllowed(defender, attacker)) return;

	local cerberus = null;
	try { cerberus = defender.getSkills().getSkillByID("actives.flandre_Cerberus"); }
	catch (e) {}

	if (cerberus == null) return;

	::Flandre.IsCountering = true;

	try
	{
		::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(defender) + "Turn back this blow!");
	}
	catch (e) {}

	// 反击不消耗 AP 与疲劳，直接执行技能效果
	try { cerberus.castCerberus(defender, attacker); }
	catch (e) { ::Flandre.log("counter cast error: " + e); }

	::Flandre.IsCountering = false;
};

::Flandre.log("counter hook installed");
