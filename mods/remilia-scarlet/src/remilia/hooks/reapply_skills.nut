// A Kindred's Blood Arts / Embrace / Blood Bag are IsSerialized=false actives, so loading a save
// strips them (the trait and the serialized flags survive, but the active skills are gone -> the
// action bar is empty). On world load we re-grant them to every roster Kindred. BB can't save
// mid-tactical, so world_state.onDeserialize always fires on the world map with a valid roster.
// 读档会回到世界地图；Remilia.Battle 是进程内战斗临时状态，不属于存档，必须先清空。
::Remilia.MH.hook("scripts/states/world_state", function(q) {
	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);

		try
		{
			::Remilia.resetPool();

			if (::World != null && ::World.getPlayerRoster() != null)
			{
				foreach( bro in ::World.getPlayerRoster().getAll() )
				{
					if (bro != null) ::Remilia.reapplyKindredSkills(bro);
				}
			}
		}
		catch (e) { ::Remilia.log("reapply-on-load error: " + e); }
	}
});

