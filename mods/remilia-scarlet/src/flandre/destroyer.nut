// 掌中的破坏者 —— 芙兰的专属「饥渴」机制。
//
// 与大小姐那套血池驱动的饥渴完全无关：
//   - 连续 7 天没有击杀任何单位 → 触发
//   - 任意击杀即解除并重新计时（穿甲持械的普通攻击击杀同样有效，不需要吸血）
//   - 不叠加：触发后维持一层，再久不杀也不会继续恶化
//
// 效果是「更野但更脆」：最大生命 -20%，主动 +10%，近战 +10%。

::Flandre.hasDestroyer <- function( _actor )
{
	if (_actor == null) return false;
	try { return _actor.getSkills().hasSkill(::Flandre.Config.DestroyerEffectID); }
	catch (e) { return false; }
};

::Flandre.getDaysSinceKill <- function( _actor )
{
	if (_actor == null) return 0;
	try { return _actor.getFlags().getAsInt(::Flandre.Config.DestroyerFlag); }
	catch (e) { return 0; }
};

::Flandre.setDaysSinceKill <- function( _actor, _v )
{
	if (_actor == null) return;
	try { _actor.getFlags().set(::Flandre.Config.DestroyerFlag, _v < 0 ? 0 : _v); }
	catch (e) {}
};

// 击杀后调用：清零计时并摘掉状态。
::Flandre.satisfyDestroyer <- function( _actor )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor)) return;

	::Flandre.setDaysSinceKill(_actor, 0);

	if (::Flandre.hasDestroyer(_actor))
	{
		local oldMax = 0;
		try { oldMax = _actor.getHitpointsMax(); } catch (e) {}

		try
		{
			_actor.getSkills().removeByID(::Flandre.Config.DestroyerEffectID);
			_actor.getSkills().update();
			::Flandre.log("destroyer satisfied");
		}
		catch (e) {}

		// 生命上限回升，按比例换算当前血量
		try
		{
			local newMax = _actor.getHitpointsMax();
			if (newMax != oldMax) ::Flandre.rescaleHitpoints(_actor, oldMax, newMax);
		}
		catch (e) {}
	}
};

// 每日 tick（由第一血裔特质的 onNewDay 驱动）
::Flandre.tickDestroyer <- function( _actor )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor)) return;

	local days = ::Flandre.getDaysSinceKill(_actor) + 1;
	::Flandre.setDaysSinceKill(_actor, days);

	if (days < ::Flandre.Config.DestroyerDays) return;
	if (::Flandre.hasDestroyer(_actor)) return;   // 不叠加

	local oldMax = 0;
	try { oldMax = _actor.getHitpointsMax(); } catch (e) {}

	try
	{
		local effect = ::new(::Flandre.Config.DestroyerEffectScript);
		_actor.getSkills().add(effect);
		_actor.getSkills().update();
		::Flandre.log("destroyer triggered after " + days + " days");
	}
	catch (e) { ::Flandre.log("tickDestroyer error: " + e); }

	// 生命上限下降，按比例换算，避免当前血量高于新上限
	try
	{
		local newMax = _actor.getHitpointsMax();
		if (newMax != oldMax) ::Flandre.rescaleHitpoints(_actor, oldMax, newMax);
	}
	catch (e) {}
};

::Flandre.log("destroyer loaded");
