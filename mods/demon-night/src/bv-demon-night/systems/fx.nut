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

	// One burst of a vanilla particle table on a tile. _mult scales the amount of particles, _top draws over units.
	// TerrainDropdownParticles is indexed by the tile's terrain subtype (vanilla actor.nut).
	function burst( _tile, _tableName, _mult, _offsetY, _top )
	{
		if (!this.enabled() || _tile == null) return;
		local t = this.table(_tableName);
		if (t == null) return;
		try
		{
			if (_tableName == "TerrainDropdownParticles") t = t[_tile.Subtype];
			local off = null;
			if (_offsetY != 0) { try { off = ::createVec(0, _offsetY); } catch (e) { off = null; } }
			foreach (e in t)
			{
				local q = ::Math.max(1, ::Math.floor(e.Quantity * _mult));
				local l = ::Math.max(1, ::Math.floor(e.LifeTimeQuantity * _mult));
				if (off != null) ::Tactical.spawnParticleEffect(_top, e.Brushes, _tile, e.Delay, q, l, e.SpawnRate, e.Stages, off);
				else ::Tactical.spawnParticleEffect(_top, e.Brushes, _tile, e.Delay, q, l, e.SpawnRate, e.Stages);
			}
		}
		catch (e) { this.fail("burst " + _tableName + ": " + e); }
	}

	// Plays a list of [table, mult, offsetY, onTop] layers on a tile.
	function play( _tile, _layers )
	{
		foreach (l in _layers) this.burst(_tile, l[0], l[1], l[2], l[3]);
	}

	function fail( _msg )
	{
		if (("FxFailLogged" in ::BVDemonNight) && ::BVDemonNight.FxFailLogged >= 5) return;
		::BVDemonNight.FxFailLogged <- (("FxFailLogged" in ::BVDemonNight) ? ::BVDemonNight.FxFailLogged : 0) + 1;
		::logInfo("[Demon Night][Fx] failed: " + _msg);
	}

	// Movement: every skill has its own start (left tile) and end (arrival tile) layers.
	// Layer = [vanilla table, amount, vertical offset, drawn on top]. Tables: vanilla teleport (SpiritWalk), darkflight,
	// lightning storm, acid flask, kraken devour, raise undead, daze bomb, burn, dust, terrain debris.
	Moves = {
		"bv_demon_night.move.kraken_rush": { s = [["RaiseFromGroundParticles", 2.0, 0, false], ["TerrainDropdownParticles", 1.5, 0, false]], e = [["KrakenDevourParticles", 1.0, 0, false]] },
		"bv_demon_night.move.ghost_ring": { s = [["SpiritWalkStartParticles", 1.0, 0, false]], e = [["SpiritWalkEndParticles", 1.0, 0, false]] },
		"bv_demon_night.move.slime_sink": { s = [["AcidParticles", 1.0, 0, true]], e = [["AcidParticles", 1.2, 0, true], ["RaiseFromGroundParticles", 1.0, 0, false]] },
		"bv_demon_night.move.night_crossing": { s = [["DarkflightStartParticles", 1.0, 0, false]], e = [["DarkflightEndParticles", 1.0, 0, false]] },
		"bv_demon_night.move.wind_echo": { s = [["DustParticles", 3.0, 20, false]], e = [["DustParticles", 2.0, 40, false], ["TerrainDropdownParticles", 1.0, 0, false]] },
		"bv_demon_night.move.frost_stride": { s = [["DazeParticles", 1.0, 0, false]], e = [["DazeParticles", 1.0, 0, false], ["DustParticles", 0.5, 20, false]] },
		"bv_demon_night.move.behind_shadow": { s = [["LichParticles", 1.5, 30, false]], e = [["DarkflightEndParticles", 1.0, 0, false]] },
		"bv_demon_night.move.shadow_step": { s = [["DarkflightStartParticles", 0.6, 0, false]], e = [["LichParticles", 1.0, 30, false]] },
		"bv_demon_night.move.mist_glide": { s = [["SpiritWalkStartParticles", 0.6, 0, false], ["DustParticles", 1.0, 30, false]], e = [["DustParticles", 1.5, 40, false]] },
		"bv_demon_night.move.moon_leap": { s = [["TerrainDropdownParticles", 1.5, 0, false], ["DustParticles", 1.5, 0, false]], e = [["LightningParticles", 0.5, 0, true], ["TerrainDropdownParticles", 2.0, 0, false]] },
		"bv_demon_night.move.pull_thread": { s = [["LightningParticles", 0.4, 0, true]], e = [["LichParticles", 1.0, 30, false]] },
		"bv_demon_night.move.rift": { s = [["LightningParticles", 0.6, 0, true], ["DarkflightStartParticles", 0.6, 0, false]], e = [["LightningParticles", 0.6, 0, true], ["DarkflightEndParticles", 0.6, 0, false]] },
		"bv_demon_night.move.shade_swap": { s = [["SpiritWalkStartParticles", 1.0, 0, false]], e = [["DarkflightEndParticles", 1.0, 0, false]] },
		"bv_demon_night.move.vanish_strike": { s = [["DarkflightStartParticles", 1.5, 0, false]], e = [["LightningParticles", 0.5, 0, true], ["DustParticles", 1.0, 20, false]] },
		"bv_demon_night.move.double_step": { s = [["DustParticles", 1.0, 20, false]], e = [["DustParticles", 1.0, 20, false]] }
	},
	MoveDefault = { s = [["DustParticles", 2.0, 20, false], ["LichParticles", 1.0, 30, false]], e = [["RaiseFromGroundParticles", 1.5, 0, false], ["LichParticles", 1.0, 30, false]] },

	function moveProfile( _id )
	{
		if (_id in this.Moves) return this.Moves[_id];
		return this.MoveDefault;
	},
	function moveStart( _id, _tile ) { this.play(_tile, this.moveProfile(_id).s); }
	function moveEnd( _id, _tile ) { this.play(_tile, this.moveProfile(_id).e); }

	// Strikes: one look per melee skill, so the hits are told apart at a glance.
	Strikes = {
		claw = [["LightningParticles", 0.5, 0, true], ["DustParticles", 0.3, 30, false]],
		gale = [["TerrainDropdownParticles", 1.0, 0, false], ["DustParticles", 0.8, 40, false]],
		feed = [["GruesomeFeastParticles", 1.0, 0, false]],
		shot = [["LightningParticles", 0.7, 0, true], ["BurnParticles", 0.4, 0, false]]
	},
	function strike( _kind, _tile )
	{
		if (_kind in this.Strikes) this.play(_tile, this.Strikes[_kind]);
	}
	function shotFrom( _tile ) { this.play(_tile, [["DarkflightStartParticles", 0.4, 0, false]]); }

	// Death: the body turns to dust and vanishes. Several waves so the cloud lingers while the corpse is removed.
	function dust( _tile )
	{
		this.burst(_tile, "DustParticles", 5.0, 20, false);
		this.burst(_tile, "DustParticles", 3.0, 60, false);
		this.burst(_tile, "LichParticles", 2.0, 40, false);
	}
};
