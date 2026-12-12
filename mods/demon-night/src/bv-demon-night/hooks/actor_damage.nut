// One hook point for everything that needs to see damage dealt to an actor.
// Milestone 1: damage meter only. Milestone 3 adds the demon damage rules (docs/COMBAT_RULES.md) here.
::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onDamageReceived = @(__original) function( _attacker, _skill, _hitInfo )
	{
		local meter = ::BVDemonNight.Meter;
		local hpBefore = this.getHitpoints();
		try { ::BVDemonNight.Passive.beforeHit(this, _attacker, _skill, _hitInfo); } catch (e) {}
		if (!meter.enabled())
		{
			local r0 = __original(_attacker, _skill, _hitInfo);
			try { ::BVDemonNight.DamageCap.apply(this, hpBefore); } catch (e) { ::BVDemonNight.warn("cap error: " + e); }
			try { ::BVDemonNight.Knockback.onHit(this, _attacker); } catch (e) { ::BVDemonNight.warn("knockback error: " + e); }
			try { ::BVDemonNight.Awaken.check(this); } catch (e) { ::BVDemonNight.warn("awaken error: " + e); }
			try { ::BVDemonNight.Evolve.countKill(_attacker, this, _skill); } catch (e) { ::BVDemonNight.warn("kill count error: " + e); }
			try { ::BVDemonNight.NoRiseMark(this, _attacker); } catch (e) {}
		try { ::BVDemonNight.Passive.onHit(this, _attacker, _skill); } catch (e) {}
		try { ::BVDemonNight.Passive.afterHit(this, _attacker, hpBefore); } catch (e) {}
			return r0;
		}
		::BVDemonNight.Probe.runTactical(this);
		local hp0 = this.getHitpoints();
		local armor0 = meter.armorOf(this);
		local result = __original(_attacker, _skill, _hitInfo);
		try { ::BVDemonNight.DamageCap.apply(this, hpBefore); } catch (e) { ::BVDemonNight.warn("cap error: " + e); }
		try { meter.record(this, _attacker, _skill, hp0 - this.getHitpoints(), armor0 - meter.armorOf(this)); }
		catch (e) { ::BVDemonNight.warn("meter error: " + e); }
		// Diagnostic (v0.9.38): a unit whose HP is 0 or less after a hit but is still alive keeps taking turns.
		// Log the state so the next battle shows which hit left it on the field and which skill did it.
		// A unit at 0 HP or less that is still alive (bleeding and other damage over time skip the vanilla kill):
		// finish the death with the vanilla kill(), which is the same call the normal hit path makes.
		if (this.getHitpoints() <= 0 && this.isAlive())
		{
			::logInfo("[Demon Night][Death] forced kill: " + this.getName() + " hp=" + this.getHitpoints() + " attacker=" + (_attacker != null ? _attacker.getName() : "null") + " skill=" + (_skill != null ? _skill.getName() : "null"));
			try { this.kill(_attacker, _skill, this.Const.FatalityType.None); } catch (e) { ::BVDemonNight.warn("forced kill failed: " + e); }
		}
		try { ::BVDemonNight.Knockback.onHit(this, _attacker); } catch (e) { ::BVDemonNight.warn("knockback error: " + e); }
		try { ::BVDemonNight.Awaken.check(this); } catch (e) { ::BVDemonNight.warn("awaken error: " + e); }
		try { ::BVDemonNight.Evolve.countKill(_attacker, this, _skill); } catch (e) { ::BVDemonNight.warn("kill count error: " + e); }
		try { ::BVDemonNight.NoRiseMark(this, _attacker); } catch (e) {}
		try { ::BVDemonNight.Passive.onHit(this, _attacker, _skill); } catch (e) {}
		try { ::BVDemonNight.Passive.afterHit(this, _attacker, hpBefore); } catch (e) {}
		return result;
	};
});

// Bleeding and other damage over time do not pass the hit hook: a unit at 0 HP or less that is still alive at the
// start of its turn is finished here with the vanilla kill(), so no brother stays standing after death.
::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onTurnStart = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.NoRiseSweep(); } catch (e) {}
		try { ::BVDemonNight.Passive.onTurnStart(this); } catch (e) {}
		try
		{
			if (this.getHitpoints() <= 0 && this.isAlive())
			{
				::logInfo("[Demon Night][Death] turn-start kill (deferred): " + this.getName() + " hp=" + this.getHitpoints());
				// Deferred one virtual tick: killing inside the turn-start call re-entered the turn sequence (a freeze).
				::Time.scheduleEvent(::TimeUnit.Virtual, 1, function ( _u )
				{
					try
					{
						if (_u.isAlive() && _u.getHitpoints() <= 0) _u.kill(null, null, ::Const.FatalityType.None);
						::BVDemonNight.NoRiseSweep();
					}
					catch (e) {}
				}, this);
			}
		}
		catch (e) { ::BVDemonNight.warn("turn-start kill error: " + e); }
		return r;
	};
});

// Install the resurrect guard once the tactical state is up (Tactical.Entities exists only in battle).
::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.NoRiseInstall(); } catch (e) {}
		return r;
	};
});
