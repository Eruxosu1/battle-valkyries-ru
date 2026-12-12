// Attack animation for demons: the attacking bust lunges toward the target and comes back (three steps on
// scheduled virtual-time events). Uses only the sprite offset API the sprite code already uses (body.Offset).
// Unverified in game: the offset units and the direction sign; the first test shows it.
::BVDemonNight.Anim <- {
	Dist = 14,
	Step = 0.06,

	function lunge( _user, _targetTile )
	{
		try
		{
			local body = _user.getSprite("body");
			if (body == null) return;
			local dir = _targetTile.Coords.X > _user.getTile().Coords.X ? 1 : -1;
			local d = this.Dist * dir;
			this.schedule(body, d, 1);
			this.schedule(body, d / 2, 2);
			this.schedule(body, 0, 3);
		}
		catch (e) { ::logInfo("[Demon Night][Anim] lunge skipped: " + e); }
	},

	function schedule( _body, _x, _i )
	{
		::Time.scheduleEvent(::TimeUnit.Virtual, this.Step * _i, this.apply, { Body = _body, X = _x });
	},

	function apply( _data )
	{
		try { _data.Body.Offset.X = _data.X; } catch (e) {}
	}
};
