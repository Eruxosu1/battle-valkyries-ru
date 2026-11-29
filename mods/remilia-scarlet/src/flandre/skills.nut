// 技能授予。
//
// 与大小姐一致的策略：七个技能一次性全部授予，永远留在技能栏上，
// 未达阶段 / 未裸装时由技能自己的 isUsable() 置灰，而不是把技能移除。
// 配合固定的 m.Order，槽位不会随解锁状态移动，快捷键位置始终稳定。

::Flandre.grantAllSkills <- function( _actor )
{
	if (_actor == null) return;

	foreach( key, spec in ::Flandre.Config.Skills )
	{
		try
		{
			local id = "actives.flandre_" + key;
			if (_actor.getSkills().hasSkill(id)) continue;

			_actor.getSkills().add(::new(spec.Script));
		}
		catch (e) { ::Flandre.log("grant skill " + key + " error: " + e); }
	}

	// 移除徒手技能组（与大小姐一致）。她是空手战斗的，但用的是专属技能，
	// 原版的徒手攻击/擒抱/踢击留着只会占技能栏、干扰快捷键。
	try { if ("removeUnarmedSkills" in ::Remilia) ::Remilia.removeUnarmedSkills(_actor); } catch (e) {}

	try { _actor.getSkills().update(); } catch (e) {}
};

// 阶段变化后调一次，让技能重新计算可用性并刷新提示文本。
::Flandre.refreshSkills <- function( _actor )
{
	if (_actor == null) return;

	::Flandre.grantAllSkills(_actor);

	try { _actor.getSkills().update(); } catch (e) {}
	try { _actor.setDirty(true); } catch (e) {}
};

::Flandre.log("skills loaded");
