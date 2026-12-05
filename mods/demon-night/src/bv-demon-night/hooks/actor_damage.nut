// One hook point for everything that needs to see damage dealt to an actor.
// Milestone 1: damage meter only. Milestone 3 adds the demon damage rules (docs/COMBAT_RULES.md) here.
::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onDamageReceived = @(__original) function( _attacker, _skill, _hitInfo )
	{
		local meter = ::BVDemonNight.Meter;
		local hpBefore = this.getHitpoints();
		if (!meter.enabled())
		{
			local r0 = __original(_attacker, _skill, _hitInfo);
			try { ::BVDemonNight.DamageCap.apply(this, hpBefore); } catch (e) { ::BVDemonNight.warn("cap error: " + e); }
			try { ::BVDemonNight.Knockback.onHit(this, _attacker); } catch (e) { ::BVDemonNight.warn("knockback error: " + e); }
			return r0;
		}
		::BVDemonNight.Probe.runTactical(this);
		local hp0 = this.getHitpoints();
		local armor0 = meter.armorOf(this);
		local result = __original(_attacker, _skill, _hitInfo);
		try { ::BVDemonNight.DamageCap.apply(this, hpBefore); } catch (e) { ::BVDemonNight.warn("cap error: " + e); }
		try { meter.record(this, _attacker, _skill, hp0 - this.getHitpoints(), armor0 - meter.armorOf(this)); }
		catch (e) { ::BVDemonNight.warn("meter error: " + e); }
		try { ::BVDemonNight.Knockback.onHit(this, _attacker); } catch (e) { ::BVDemonNight.warn("knockback error: " + e); }
		return result;
	};
});
