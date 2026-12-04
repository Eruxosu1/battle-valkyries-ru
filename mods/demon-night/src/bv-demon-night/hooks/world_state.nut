// Poll the world once every half second (same approach as Battle Valkyries' Disaster Wheel).
::BVDemonNight.PollState <- { LastPoll = -1.0 };

::BVDemonNight.MH.hook("scripts/states/world_state", function(q) {
	q.onUpdate = @(__original) function()
	{
		local result = __original();
		local bv = ::BVDemonNight;
		if (this.m.CombatProperties == null && bv.Meter.Data != null)
		{
			try { bv.Meter.flushBattle(); } catch (e) { bv.warn("meter flush error: " + e); }
		}
		if (this.m.IsGameOver || this.m.CombatProperties != null) return result;
		local now = ::Time.getRealTimeF();
		if (now < bv.PollState.LastPoll || now - bv.PollState.LastPoll >= 0.5)
		{
			bv.PollState.LastPoll = now;
			if (this.m.MenuStack != null && this.m.MenuStack.hasBacksteps())
			{
				bv.PollState.MenuBlocked <- ("MenuBlocked" in bv.PollState) ? bv.PollState.MenuBlocked + 1 : 1;
				if (bv.PollState.MenuBlocked % 200 == 1) ::logInfo("[Demon Night][Tick] skipped: menu stack has backsteps (count=" + bv.PollState.MenuBlocked + ")");
			}
			else
			{
				try
				{
					if (::World != null && ::World.Flags != null && ::World.State != null && ::World.State.getPlayer() != null
						&& ::World.State.getCombatStartTime() == 0 && bv.setting("EnableDemonNight") == true)
					{
						bv.Probe.runWorld();
						bv.Region.tick();
					}
				}
				catch (e) { bv.warn("tick error: " + e); }
			}
		}
		return result;
	};
	q.onDeserialize = @(__original) function( _in )
	{
		::BVDemonNight.PollState.LastPoll = -1.0;
		return __original(_in);
	};
	q.startNewCampaign = @(__original) function()
	{
		::BVDemonNight.PollState.LastPoll = -1.0;
		return __original();
	};
});
