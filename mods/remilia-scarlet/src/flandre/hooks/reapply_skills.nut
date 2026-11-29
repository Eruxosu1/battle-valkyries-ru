// 读档补回二小姐的非序列化技能与状态面板。
//
// 七个专属技能在 setupSkill 里是 IsSerialized = false（和大小姐的血术一致），
// 所以读档之后它们会全部消失——特质与 flag 还在，但技能栏空了。
// 两个常驻状态面板（禁忌的毁灭冲动 / 濒死反应）同理。
//
// 与大小姐用同一个时机：world_state.onDeserialize。BB 不能在战斗中存档，
// 所以这个回调一定发生在世界地图上，队伍名单是有效的。
::Flandre.MH.hook("scripts/states/world_state", function(q) {
	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);

		try
		{
			// 阶段/击杀计数是进程内战斗临时状态，不属于存档，先清空
			try { ::Flandre.resetBattle(); } catch (rb) {}

			if (::World != null && ::World.getPlayerRoster() != null)
			{
				foreach( bro in ::World.getPlayerRoster().getAll() )
				{
					if (bro == null || !::Flandre.isFlandreActor(bro)) continue;

					try { ::Flandre.grantAllSkills(bro); } catch (gs) {}
					try { ::Flandre.refreshImpulse(bro); } catch (ri) {}
					try { bro.getSkills().update(); } catch (up) {}
				}
			}
		}
		catch (e) { ::Flandre.log("reapply-on-load error: " + e); }
	}
});

::Flandre.log("reapply hooks installed");
