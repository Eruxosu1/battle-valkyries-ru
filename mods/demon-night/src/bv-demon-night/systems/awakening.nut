// Demon awakening (TZ 5). Only CLAN demons awaken (TZ 4: wild demons never do).
// Two checks, each made once per demon: at 50% HP or below and at 25% HP or below, 20% chance each.
// At most one awakening per demon, at most 5 awakened clan demons per battle.
// On success the demon moves from stage I to stage II. Interrupting the action and the transformation
// presentation are visual (stage 4); here only the state and the damage bonus change.
// Stage II damage bonus is a placeholder (x1.25) until stage II skill versions are written.
::BVDemonNight.Awaken <- {
	Battle = 0,
	Limit = 5,
	Chance = 20,
	Bonus = 1.25,

	function reset()
	{
		this.Battle = 0;
	},

	// Called after each hit on a demon. Returns true if the demon awakened now.
	function check( _actor )
	{
		if (_actor == null || _actor.getFlags().get("BVDemon") != true) return false;
		if (_actor.getFlags().get("BVDemonClan") == null) return false;   // wild demons do not awaken
		if (_actor.getFlags().get("BVDemonAwakened") == true) return false;
		local maxHp = _actor.getHitpointsMax();
		if (maxHp <= 0) return false;
		local frac = _actor.getHitpoints().tofloat() / maxHp.tofloat();
		local t1 = _actor.getFlags().get("BVAwakenT1");
		local t2 = _actor.getFlags().get("BVAwakenT2");
		if (!t1 && frac <= 0.5)
		{
			_actor.getFlags().set("BVAwakenT1", true);
			return this.roll(_actor, "50%");
		}
		if (!t2 && frac <= 0.25)
		{
			_actor.getFlags().set("BVAwakenT2", true);
			return this.roll(_actor, "25%");
		}
		return false;
	},

	function roll( _actor, _label )
	{
		if (this.Battle >= this.Limit)
		{
			::logInfo("[Demon Night][Awaken] limit reached (" + this.Limit + "), no awakening for " + _actor.getName());
			return false;
		}
		if (::Math.rand(1, 100) > this.Chance)
		{
			::logInfo("[Demon Night][Awaken] " + _label + " check failed: " + _actor.getName());
			return false;
		}
		this.Battle++;
		_actor.getFlags().set("BVDemonAwakened", true);
		_actor.getFlags().set("BVDemonAwakenRound", ::Time.getRound());
		try { _actor.m.Profile.Stage = "II"; } catch (e) {}
		// Awakening visual (TZ 5): the transformation burst on the demon's tile. The action in progress is interrupted:
		// the demon loses its remaining action points for this turn.
		try { ::BVDemonNight.Fx.burst(_actor.getTile(), "LightningParticles", 1.5, 0, false); } catch (e) {}
		try { _actor.setActionPoints(0); } catch (e) {}
		this.scaleStats(_actor, ::BVDemonNight.Config.AwakenStatMult);
		::BVDemonNight.Loadout.restage(_actor);
		::logInfo("[Demon Night][Awaken] " + _label + " check passed: " + _actor.getName() + " awakened (" + this.Battle + "/" + this.Limit + ")");
		return true;
	},

	// Stats of a demon scaled by a factor: all combat and base stats EXCEPT hit points (TZ / design rule).
	function scaleStats( _actor, _factor )
	{
		local cp = _actor.m.CurrentProperties;
		local names = [ "MeleeSkill", "RangedSkill", "MeleeDefense", "RangedDefense", "Initiative", "Stamina", "Bravery" ];
		local parts = [];
		foreach (n in names)
		{
			try
			{
				local before = cp[n];
				cp[n] = this.Math.round(before * _factor);
				parts.push(n + " " + before + "->" + cp[n]);
			}
			catch (e) {}
		}
		::logInfo("[Demon Night][Stats] scaled x" + _factor + " " + _actor.getName() + ": " + ::BVDemonNight.Plan.join(parts));
	},

	// Damage bonus for an awakened demon (applied to its own attacks when the skill reads it).
	function bonusOf( _actor )
	{
		return (_actor.getFlags().get("BVDemonAwakened") == true) ? this.Bonus : 1.0;
	}
};

::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.Awaken.reset(); } catch (e) {}
		return r;
	};
});
