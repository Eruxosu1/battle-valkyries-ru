// Demon death (TZ section 22): the body greys out and dissolves into dust from the TOP DOWN, then leaves the field.
// Sprites are ranked from the head down; each one fades in turn, and every step releases a dust burst placed a little
// lower than the previous one, so the dissolve travels downwards. Vanilla actor.kill() calls removeFromMap()
// synchronously, so a demon's removeFromMap() is deferred here until the last step.
// Unverified in game: the vertical direction of the dust offset (positive = up is assumed; the first test shows it).
::BVDemonNight.DustFade <- {
	Steps = 10,
	StepDelay = 0.12,
	// Top to bottom: hair and head first, then the torso, then the base.
	Sprites = [ "hair", "beard", "beard_top", "tattoo_head", "head", "helmet", "helmet_damage", "body", "tattoo_body", "armor", "surcoat", "shaft", "socket", "background" ],
	Span = 0.3,

	function start( _actor )
	{
		_actor.m.DustFading <- true;
		_actor.m.DustTile <- _actor.getTile();
		this.step(_actor, 0);
	},

	function step( _actor, _i )
	{
		local frac = this.Math.minf(1.0, _i.tofloat() / this.Steps.tofloat());
		try
		{
			local n = this.Sprites.len();
			for (local j = 0; j < n; j++)
			{
				local start = (j.tofloat() / n.tofloat()) * (1.0 - this.Span);
				local p = this.Math.minf(1.0, this.Math.maxf(0.0, (frac - start) / this.Span));
				local s = null;
				try { s = _actor.getSprite(this.Sprites[j]); } catch (e) { s = null; }
				if (s == null) continue;
				s.Alpha = (255.0 * (1.0 - p)).tointeger();
				s.Saturation = 1.0 - p;
			}
		}
		catch (e) { ::logInfo("[Demon Night][Dust] fade step failed: " + e); }

		// The dust front moves down: high at the first step, low at the last.
		try
		{
			if (("DustTile" in _actor.m) && _actor.m.DustTile != null)
			{
				local offY = (60.0 * (1.0 - frac)).tointeger() - 20;
				::BVDemonNight.Fx.burst(_actor.m.DustTile, "DustParticles", 1.5, offY, false);
			}
		}
		catch (e) { ::logInfo("[Demon Night][Dust] burst failed: " + e); }

		if (_i < this.Steps)
		{
			::Time.scheduleEvent(::TimeUnit.Virtual, this.StepDelay, this.stepCallback, { Actor = _actor, Index = _i + 1 });
		}
		else
		{
			_actor.m.DustDone <- true;
			::logInfo("[Demon Night][Dust] faded top-down: " + _actor.getName());
			try { _actor.removeFromMap(); } catch (e) { ::logInfo("[Demon Night][Dust] removal failed: " + e); }
		}
	},

	function stepCallback( _data )
	{
		::BVDemonNight.DustFade.step(_data.Actor, _data.Index);
	}
};
