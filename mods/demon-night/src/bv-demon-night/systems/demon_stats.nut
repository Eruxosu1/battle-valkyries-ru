// Demon combat stats from the company. Every stat is derived the same way, each in its own slot:
// - ORDINARY demons: base = average of the DemonStatTopN strongest valkyries for that stat (fewer if fewer exist);
//   each demon's value = base x random(1 - spread .. 1 + spread) per stat (DemonStatSpread = 0.2).
// - LOWER moons: base = best brother's value for the stat, x random(1.00 .. 1.25).
// - UPPER moons: base = best brother's value, x random(1.25 .. 1.75).
// - MUZAN: base = best brother's value, x random(2.00 .. 3.00).
// - Ranged demons: when the company's melee lags its ranged by DemonStatLagSwap or more, the ranged skill comes from
//   the MELEE base and the melee skill from the RANGED base (capped at the melee base); otherwise ranged from the
//   ranged base and melee at most 80% of the melee base.
// Hit points are NOT derived from the company (own logic).
// Without valkyries in the roster the demon keeps its defaults: attacks need valkyries (design rule).
::BVDemonNight.Stats <- {

	function valkyries()
	{
		local out = [];
		try
		{
			foreach (b in ::World.getPlayerRoster().getAll())
			{
				local id = b.getBackground().getID();
				if (typeof id == "string" && id.find("valkyrie") != null) out.push(b);
			}
		}
		catch (e) { ::BVDemonNight.warn("stats: roster unavailable (" + e + ")"); }
		return out;
	},

	// Average of the top `n` values of `stat` over `list` (current properties). null if no data.
	function topAverage( _list, _stat, _n )
	{
		local vals = [];
		foreach (b in _list)
		{
			try { vals.push(b.getCurrentProperties()[_stat]); } catch (e) {}
		}
		if (vals.len() == 0) return null;
		vals.sort(function(a, b) { return a < b ? 1 : (a > b ? -1 : 0); });
		local n = this.Math.min(_n, vals.len());
		local sum = 0.0;
		for (local i = 0; i < n; i++) sum += vals[i];
		return sum / n;
	},

	// Best (maximum) value of `stat` over `list`. null if no data.
	function bestValue( _list, _stat )
	{
		local best = null;
		foreach (b in _list)
		{
			local v = null;
			try { v = b.getCurrentProperties()[_stat]; } catch (e) { v = null; }
			if (v != null && (best == null || v > best)) best = v;
		}
		return best;
	},

	// Random factor in [lo, hi].
	function rollRange( _lo, _hi )
	{
		return _lo + this.Math.rand(0, 1000) / 1000.0 * (_hi - _lo);
	},

	// Ordinary demons: +-spread around the top-N average.
	function rollOrdinary( _list, _stat )
	{
		local spread = ::BVDemonNight.Config.DemonStatSpread;
		local baseVal = this.topAverage(_list, _stat, ::BVDemonNight.Config.DemonStatTopN);
		if (baseVal == null) return null;
		return baseVal * this.rollRange(1.0 - spread, 1.0 + spread);
	}

	// Moon tiers: best brother's value x factor range.
	function rollTier( _list, _stat, _kind )
	{
		local best = this.bestValue(_list, _stat);
		if (best == null) return null;
		if (_kind == "lower") return best * this.rollRange(1.00, 1.25);
		if (_kind == "upper") return best * this.rollRange(1.25, 1.75);
		if (_kind == "muzan") return best * this.rollRange(2.00, 3.00);
		return null;
	}

	// Stats every demon has (hit points excluded).
	function statNames()
	{
		return [ "MeleeSkill", "RangedSkill", "MeleeDefense", "RangedDefense", "Initiative", "Stamina", "Bravery" ];
	},

	// Applies the stats to a demon's BASE properties (call before CurrentProperties is cloned).
	// _kind: "ordinary" (default), "lower", "upper", "muzan". _ranged: far-shot demon.
	function apply( _demon, _p, _ranged, _kind = "ordinary" )
	{
		local c = ::BVDemonNight.Config;
		local list = this.valkyries();
		if (list.len() == 0)
		{
			::logInfo("[Demon Night][Stats] no valkyries in roster; demon keeps its default stats");
			return;
		}

		local rolled = {};
		foreach (stat in this.statNames())
		{
			local v = (_kind == "ordinary") ? this.rollOrdinary(list, stat) : this.rollTier(list, stat, _kind);
			if (v != null) rolled[stat] <- v;
		}

		// Ranged demons: the melee/ranged swap rule on the two combat skills.
		if (_ranged && _kind == "ordinary" && ("MeleeSkill" in rolled) && ("RangedSkill" in rolled))
		{
			local melee = this.topAverage(list, "MeleeSkill", c.DemonStatTopN);
			local ranged = this.topAverage(list, "RangedSkill", c.DemonStatTopN);
			if (melee != null && ranged != null)
			{
				if (melee - ranged >= c.DemonStatLagSwap)
				{
					rolled.RangedSkill = melee * this.rollRange(1.0 - c.DemonStatSpread, 1.0 + c.DemonStatSpread);
					rolled.MeleeSkill = this.Math.min(melee, ranged * this.rollRange(1.0 - c.DemonStatSpread, 1.0 + c.DemonStatSpread));
				}
				else
				{
					rolled.RangedSkill = ranged * this.rollRange(1.0 - c.DemonStatSpread, 1.0 + c.DemonStatSpread);
					rolled.MeleeSkill = this.Math.min(melee, melee * 0.8 * this.rollRange(1.0 - c.DemonStatSpread, 1.0 + c.DemonStatSpread));
				}
			}
		}

		local parts = [];
		foreach (stat, v in rolled)
		{
			_p[stat] = this.Math.round(v);
			parts.push(stat + "=" + this.Math.round(v));
		}
		::logInfo("[Demon Night][Stats] " + _kind + " ranged=" + _ranged + " valkyries=" + list.len() + " " + ::BVDemonNight.Plan.join(parts));
	}
};
