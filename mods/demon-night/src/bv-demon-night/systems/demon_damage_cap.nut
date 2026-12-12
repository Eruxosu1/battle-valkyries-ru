// Stage 3 (rules): per-round damage cap for demons (COMBAT_RULES / design review).
// A demon cannot lose more than a fixed share of its max HP in one battle round, however much damage hits it.
// Ordinary 35%, lower moon 16%, upper moon 11%, Muzan 7%. Only ordinary demons exist right now.
// The loss beyond the cap is given back with setHitpoints (probe: setHitpoints present on actors).
::BVDemonNight.DamageCap <- {

	function shareOf( _actor )
	{
		local kind = "ordinary";
		try { kind = _actor.getFlags().get("BVDemonKind"); } catch (e) {}
		local c = ::BVDemonNight.Config.DemonRoundCap;
		if (kind == "lower") return c.Lower;
		if (kind == "upper") return c.Upper;
		if (kind == "muzan") return c.Muzan;
		if (kind == "ordinary")
		{
			if (_actor.getFlags().get("BVDemonClan") == null) return c.Wild;
			if (_actor.getFlags().get("BVDemonAwakened") == true) return c.Awakened;
		}
		return c.Ordinary;
	},

	// Called after the damage was applied. `_hpBefore` is the HP before the hit.
	// True when this demon has already lost its whole round allowance (the cap is reached this round).
	function exhausted( _actor )
	{
		local f = _actor.getFlags();
		if (f.get("BVDemonCapRound") != ::Time.getRound()) return false;
		local cap = (this.shareOf(_actor) * _actor.getHitpointsMax()).tointeger();
		return ::BVDemonNight.Num(_actor, "BVDemonCapLoss") >= cap;
	},

	function apply( _actor, _hpBefore )
	{
		if (_actor == null || _actor.getFlags().get("BVDemon") != true) return;
		if (this.exhausted(_actor)) return;
		local r = ::Time.getRound();
		local f = _actor.getFlags();
		if (f.get("BVDemonCapRound") != r) { f.set("BVDemonCapRound", r); f.set("BVDemonCapLoss", 0); }
		local now = _actor.getHitpoints();
		local loss = _hpBefore - now;
		if (loss <= 0) return;
		local prev = f.get("BVDemonCapLoss");
		local cap = (this.shareOf(_actor) * _actor.getHitpointsMax()).tointeger();
		local total = prev + loss;
		if (total > cap)
		{
			local allowed = cap - prev;
			if (allowed < 0) allowed = 0;
			_actor.setHitpoints(_hpBefore - allowed);
			::logInfo("[Demon Night][Cap] round=" + r + " loss=" + loss + " capped to " + allowed + " (cap " + cap + " of max " + _actor.getHitpointsMax() + ")");
			f.set("BVDemonCapLoss", cap);
		}
		else
		{
			f.set("BVDemonCapLoss", total);
		}
	}
};
