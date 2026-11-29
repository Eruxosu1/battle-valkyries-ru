// 永不动摇：芙兰朵露全程免疫士气变化。
//
// 大小姐的七重奏也 hook 了同一个 checkMorale（remilia/cataclysm.nut:164）。
// Modern Hooks 的 q.<method> = @(__original) 是「包装」语义而非覆盖，
// 同一函数被 hook 两次会链式套娃，两层都会执行，所以两边可以各写各的。
//
// 硬性要求（冷启动文档 §5.5）：包装函数的参数数不能少于原函数。
// 当前 actor.nut 的真实签名是 5 个参数，所以这里必须全部声明并全部转发。
//
// 返回 false 表示「没有发生士气变化」，语义是「抵抗掉本次检定」。
// 不要改成 true（§5.6）。
::Flandre.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.checkMorale = @(__original) function( _change, _difficulty, _type = ::Const.MoraleCheckType.Default, _showIconBeforeMoraleIcon = "", _noNewLine = false )
	{
		try
		{
			if (::Flandre.isFlandreActor(this))
			{
				return false;
			}
		}
		catch (e) {}

		return __original(_change, _difficulty, _type, _showIconBeforeMoraleIcon, _noNewLine);
	}
});

::Flandre.log("morale hook installed");
