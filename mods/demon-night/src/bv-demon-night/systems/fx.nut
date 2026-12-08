// Demon Night visual effects (TACTICS section 25). Built only from vanilla particle tables so no new art is needed:
//   spawnParticleEffect(_isOnTop, Brushes, tile, Delay, Quantity, LifeTimeQuantity, SpawnRate, Stages [, offset])
// Source: vanilla actor.nut (DustParticles, RaiseFromGroundParticles), skeleton_lich.nut (LichParticles).
// Every call is wrapped: a missing table or a bad tile only skips the effect, it never breaks a turn.
::BVDemonNight.Fx <- {
	function enabled()
	{
		try { return ::BVDemonNight.Config.FxEnabled == true; } catch (e) { return false; }
	}

	function table( _name )
	{
		try
		{
			if (_name in ::Const.Tactical) return ::Const.Tactical[_name];
		}
		catch (e) {}
		return null;
	}

	// One burst of a vanilla particle table on a tile. _mult scales the amount of particles.
	function burst( _tile, _tableName, _mult, _offsetY )
	{
		if (!this.enabled() || _tile == null) return;
		local t = this.table(_tableName);
		if (t == null) return;
		try
		{
			local off = null;
			if (_offsetY != 0) { try { off = ::createVec(0, _offsetY); } catch (e) { off = null; } }
			foreach (e in t)
			{
				local q = ::Math.max(1, ::Math.floor(e.Quantity * _mult));
				local l = ::Math.max(1, ::Math.floor(e.LifeTimeQuantity * _mult));
				if (off != null) ::Tactical.spawnParticleEffect(false, e.Brushes, _tile, e.Delay, q, l, e.SpawnRate, e.Stages, off);
				else ::Tactical.spawnParticleEffect(false, e.Brushes, _tile, e.Delay, q, l, e.SpawnRate, e.Stages);
			}
		}
		catch (e) { this.fail("burst " + _tableName + ": " + e); }
	}

	function fail( _msg )
	{
		if (("FxFailLogged" in ::BVDemonNight) && ::BVDemonNight.FxFailLogged >= 5) return;
		::BVDemonNight.FxFailLogged <- (("FxFailLogged" in ::BVDemonNight) ? ::BVDemonNight.FxFailLogged : 0) + 1;
		::logInfo("[Demon Night][Fx] failed: " + _msg);
	}

	// Disappearing: dust cloud plus dark wisps (start of a movement skill, a demon leaving a tile).
	function vanish( _tile )
	{
		this.burst(_tile, "DustParticles", 2.0, 20);
		this.burst(_tile, "LichParticles", 1.0, 30);
	}

	// Appearing: a rising dark cloud (arrival of a movement skill).
	function appear( _tile )
	{
		this.burst(_tile, "RaiseFromGroundParticles", 1.5, 0);
		this.burst(_tile, "LichParticles", 1.0, 30);
	}

	// A melee strike landing on a tile: dust kick and dark flash.
	function strike( _tile )
	{
		this.burst(_tile, "DustParticles", 1.0, 30);
		this.burst(_tile, "LichParticles", 0.6, 40);
	}

	// Far shot: a dark flash where it was fired, a stronger one where it lands.
	function shotFrom( _tile ) { this.burst(_tile, "LichParticles", 0.8, 50); }
	function shotTo( _tile ) { this.strike(_tile); this.burst(_tile, "LichParticles", 1.0, 40); }

	// Death: the body turns to dust and vanishes. Several waves so the cloud lingers while the corpse is removed.
	function dust( _tile )
	{
		this.burst(_tile, "DustParticles", 5.0, 20);
		this.burst(_tile, "DustParticles", 3.0, 60);
		this.burst(_tile, "LichParticles", 2.0, 40);
	}
};
