// Demon death (TZ section 22): the body greys out and fades into dust, then leaves the field with no corpse.
// Vanilla actor.kill() calls removeFromMap() synchronously, so a demon's removeFromMap() is deferred here: the
// fade steps run on scheduled virtual-time events, and only the last step calls the real removal.
// Unverified in game: the sprite names, Alpha/Saturation ranges and the scheduling units come from vanilla usage
// (actor.nut, skill.nut); check them with the first test battle log.
::BVDemonNight.DustFade <- {
	Steps = 6,
	StepDelay = 0.15,
	Sprites = [ "body", "head", "socket", "background", "tattoo_body", "tattoo_head", "shaft", "armor", "surcoat", "hair", "beard" ],

	function start( _actor )
	{
		_actor.m.DustFading <- true;
		this.step(_actor, 0);
	},

	function step( _actor, _i )
	{
		try
		{
			local k = 1.0 - this.Math.minf(1.0, _i.tofloat() / this.Steps.tofloat());
			foreach (name in this.Sprites)
			{
				local s = null;
				try { s = _actor.getSprite(name); } catch (e) { s = null; }
				if (s == null) continue;
				s.Alpha = (255.0 * k).tointeger();
				s.Saturation = k;
			}
		}
		catch (e) { ::logInfo("[Demon Night][Dust] fade step failed: " + e); }

		if (_i < this.Steps)
		{
			::Time.scheduleEvent(::TimeUnit.Virtual, this.StepDelay, this.stepCallback, { Actor = _actor, Index = _i + 1 });
		}
		else
		{
			_actor.m.DustDone <- true;
			::logInfo("[Demon Night][Dust] faded: " + _actor.getName());
			try { _actor.removeFromMap(); } catch (e) { ::logInfo("[Demon Night][Dust] removal failed: " + e); }
		}
	},

	function stepCallback( _data )
	{
		::BVDemonNight.DustFade.step(_data.Actor, _data.Index);
	}
};
