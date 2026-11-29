// 芙兰朵露的独立入队事件。
//
// 与大小姐的入队事件互不干扰：不要求大小姐已在队伍，各自只触发一次。
// 事件本体在 scripts/events/events/flandre_join_event.nut。

// 角色构建统一走 core.nut 的 makeFlandre()，入队事件与两个起源共用同一份逻辑。
::Flandre.prepareJoinFlandre <- function( _bro )
{
	return ::Flandre.makeFlandre(_bro);
};

::Flandre.MH.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();

		try
		{
			local event = this.new(::Flandre.Config.JoinEventScript);
			this.m.Events.push(event);
			::Flandre.log("Flandre join event registered");
		}
		catch (e)
		{
			::Flandre.log("join event register error: " + e);
		}
	}
});

::Flandre.log("join events hook installed");
