// A flag that was never set reads as false in Squirrel; arithmetic and ordering on it raise an error.
// Num() returns the number stored under the key, or 0. Defined here because evolution, absorption and the damage
// cap all read counters through it (the helper was lost in an earlier change, so every evolution turn raised
// "the index 'Num' does not exist" and the evolution state never advanced).
::BVDemonNight.Num <- function ( _actor, _key )
{
	local v = _actor.getFlags().get(_key);
	return (typeof v == "integer" || typeof v == "float") ? v : 0;
};

// Demon evolution (TZ 5). Conditions, all required:
//   - the demon has awakened (stage II);
//   - 4 full rounds have passed since the awakening;
//   - it has killed at least 3 fighters and absorbed at least 3 (a fighter counts once);
//   - no other evolved demon this battle (limit 1 for the whole demon side).
// On its turn, when the conditions hold, the demon enters a cocoon: it does not act or move that turn.
// On its next turn the cocoon breaks and the demon is in stage III.
// Kills are counted in the damage hook. Absorptions are counted by the absorption skill (demon_absorb_skill.nut). Cocoon blocks actions by zeroing AP and the move pool.
::BVDemonNight.Evolve <- {
	Battle = 0,
	Limit = 1,
	Needs = 3,
	RoundsAfterAwaken = 4,

	function reset()
	{
		this.Battle = 0;
	},

	// Called from the damage hook after a hit: a fighter killed by a demon counts once.
	function countKill( _attacker, _victim, _skill )
	{
		if (_attacker == null || _victim == null) return;
		if (_attacker.getFlags().get("BVDemon") != true) return;
		if (_victim.getFlags().get("BVDemon") == true) return;
		if (_victim.isAlive()) return;
		if (!("Victims" in _attacker.m)) _attacker.m.Victims <- {};
		local key = "" + _victim.getID();
		if (key in _attacker.m.Victims) return;
		_attacker.m.Victims[key] <- true;
		local f = _attacker.getFlags();
		f.set("BVKills", ::BVDemonNight.Num(_attacker, "BVKills") + 1);
		::logInfo("[Demon Night][Evolve] " + _attacker.getName() + " kills " + _victim.getName() + " (kills " + ::BVDemonNight.Num(_attacker, "BVKills") + ")");
	},

	function eligible( _actor )
	{
		local f = _actor.getFlags();
		if (f.get("BVDemonAwakened") != true) return false;
		if (f.get("BVDemonEvolved") == true) return false;
		if (::BVDemonNight.Num(_actor, "BVKills") < this.Needs) return false;
		if (::BVDemonNight.Num(_actor, "BVAbsorbs") < this.Needs) return false;
		if (::Time.getRound() - ::BVDemonNight.Num(_actor, "BVDemonAwakenRound") < this.RoundsAfterAwaken) return false;
		if (this.Battle >= this.Limit) return false;
		return true;
	},

	// Called at the start of each demon turn.
	function onTurn( _actor )
	{
		if (_actor == null || !_actor.isAlive()) return;
		if (_actor.getFlags().get("BVDemon") != true) return;
		local f = _actor.getFlags();
		local r = ::Time.getRound();

		// The cocoon breaks on the next turn: the demon is evolved.
		if (::BVDemonNight.Num(_actor, "BVCocoonRound") > 0 && ::BVDemonNight.Num(_actor, "BVCocoonRound") < r)
		{
			f.set("BVCocoonRound", null);
			f.set("BVDemonEvolved", true);
			try { _actor.m.Profile.Stage = "III"; } catch (e) {}
			::BVDemonNight.Awaken.scaleStats(_actor, ::BVDemonNight.Config.EvolveStatMult);
			this.Battle++;
			::BVDemonNight.Loadout.restage(_actor);
			::logInfo("[Demon Night][Evolve] cocoon broke: " + _actor.getName() + " is evolved (" + this.Battle + "/" + this.Limit + ")");
			return;
		}

		if (::BVDemonNight.Num(_actor, "BVCocoonRound") == r) return;   // already in the cocoon this round: blocked
		if (!this.eligible(_actor)) return;

		// Enter the cocoon: no action and no movement this turn.
		f.set("BVCocoonRound", r);
		_actor.setActionPoints(0);
		f.set("BVMovePoolRound", r);
		f.set("BVMovePool", 0);
		::logInfo("[Demon Night][Evolve] cocoon: " + _actor.getName() + " (round " + r + ")");
	}
};

::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onTurnStart = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.Evolve.onTurn(this); } catch (e) { ::BVDemonNight.warn("evolve error: " + e); }
		return r;
	};
});
::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.Evolve.reset(); } catch (e) {}
		return r;
	};
});
