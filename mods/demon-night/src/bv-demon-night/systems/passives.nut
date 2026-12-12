// Family passives (design doc: one innate passive per family, all demon types). Implemented here:
//   Кровавый инстинкт (carnivore): a landed melee hit gives a charge (max 3, 4 at III); the next melee attack uses the
//     charges: +5% / +7% / +8% damage per charge; charges are spent on that hit; all lost after 2 demon turns without damage.
//   Живая ткань (florid): at the start of the demon's turn it regenerates 2% / 3% / 4% of max HP (not in a cocoon).
//   Демоническая плоть (oni): incoming damage -8% / -12% / -16% (applied to the raw damage before the vanilla hit, so
//     all hits are treated as physical; the damage type is not separated in this build). Stun resistance: not yet.
//   Нестабильная анатомия (grotesque): each hit taken adds a mutation charge (max 3, 4 at III); each charge -3/-4/-5%
//     raw damage; kept for the battle, lost at death.
//   Всевидящее восприятие (ocular): ranged defence +5 / +8 / +12 (see demon_ordinary getDefense); a ranged head crit on
//     the demon is turned into a body hit with 5 / 10 / 15% chance (BodyPart -> Body, BodyDamageMult -> 1.0). The
//     once-per-round dodge is not done.
// Not yet: the fire rule for Живая ткань (needs the damage type).
::BVDemonNight.Passive <- {};

// A passive popup is shown one virtual tick later, outside the damage hook (a popup spawned inside the hit crashed
// the game natively when the unit died in the same hit). Skipped if the unit is no longer alive.
::BVDemonNight.Passive.showLater <- function ( _id, _actor )
{
	try
	{
		::Time.scheduleEvent(::TimeUnit.Virtual, 1, function ( _u )
		{
			try { if (_u.isAlive()) ::BVDemonNight.PassiveAssets.popup(_id, _u); } catch (e) {}
		}, _actor);
	}
	catch (e) {}
};

::BVDemonNight.Passive.level <- function ( _actor )
{
	local p = _actor.m.rawin("Profile") ? _actor.m.Profile : null;
	if (p == null) return 0;
	return p.Stage == "III" ? 3 : (p.Stage == "II" ? 2 : 1);
};

::BVDemonNight.Passive.family <- function ( _actor )
{
	local p = _actor.m.rawin("Profile") ? _actor.m.Profile : null;
	return p == null ? "" : p.Family;
};

::BVDemonNight.Passive.charges <- function ( _actor )
{
	return ::BVDemonNight.Num(_actor, "BVBloodCharges");
};

// Melee damage multiplier from the carnivore passive (called by the attack base before it sets the damage).
::BVDemonNight.Passive.meleeMult <- function ( _actor, _skill )
{
	try
	{
		if (_actor == null || _skill == null) return 1.0;
		if (this.family(_actor) != "carnivore") return 1.0;
		if (_skill.m.MaxRange > 1) return 1.0;
		local c = this.charges(_actor);
		if (c <= 0) return 1.0;
		local lv = this.level(_actor);
		local pct = lv == 3 ? 0.08 : (lv == 2 ? 0.07 : 0.05);
		return 1.0 + c * pct;
	}
	catch (e) { return 1.0; }
};

// A demon's melee hit landed on a unit: spend the charges (the bonus was used) and count the damage turn.
::BVDemonNight.Passive.onHit <- function ( _victim, _attacker, _skill )
{
	try
	{
		if (_attacker == null || _attacker.getFlags().get("BVDemon") != true) return;
		if (_victim.getFlags().get("BVDemon") == true) return;
		_attacker.getFlags().set("BVNoDmgTurns", 0);
		if (this.family(_attacker) != "carnivore") return;
		if (_skill == null || _skill.m.MaxRange > 1) return;
		local before = this.charges(_attacker);
		local maxC = this.level(_attacker) == 3 ? 4 : 3;
		// The hit spends the charges it used (the bonus was applied to this attack), then gains one charge.
		local kept = before > 0 ? 0 : before;
		local now = this.Math.min(maxC, kept + 1);
		_attacker.getFlags().set("BVBloodCharges", now);
		::logInfo("[Demon Night][Passive] Кровавый инстинкт: " + _attacker.getName() + " charges " + now + "/" + maxC);
		::BVDemonNight.Passive.showLater("demon_passive_family_carnivore_blood_instinct", _attacker);
	}
	catch (e) { ::logInfo("[Demon Night][Passive] hit skipped: " + e); }
};

// Demon turn start: living tissue regeneration; lose the blood charges after 2 turns without damage.
::BVDemonNight.Passive.onTurnStart <- function ( _actor )
{
	try
	{
		if (_actor == null || !_actor.isAlive()) return;
		if (_actor.getFlags().get("BVDemon") != true) return;
		local f = _actor.getFlags();
		local idle = ::BVDemonNight.Num(_actor, "BVNoDmgTurns") + 1;
		f.set("BVNoDmgTurns", idle);
		if (this.family(_actor) == "carnivore" && idle >= 2) f.set("BVBloodCharges", 0);
		if (this.family(_actor) == "florid")
		{
			local cocoon = ::BVDemonNight.Num(_actor, "BVCocoonRound");
			if (cocoon == 0 || cocoon != ::Time.getRound())
			{
				local pct = this.level(_actor) == 3 ? 0.04 : (this.level(_actor) == 2 ? 0.03 : 0.02);
				local maxHp = _actor.getHitpointsMax();
				local hp = _actor.getHitpoints();
				if (hp > 0 && hp < maxHp)
				{
					local heal = this.Math.max(1, (maxHp * pct).tointeger());
					_actor.setHitpoints(this.Math.min(maxHp, hp + heal));
					::logInfo("[Demon Night][Passive] Живая ткань: " + _actor.getName() + " +" + heal + " HP");
				}
			}
		}
	}
	catch (e) { ::logInfo("[Demon Night][Passive] turn start skipped: " + e); }
};

// Before the vanilla hit: reduce the raw damage of a demon that carries a damage-reduction passive.
::BVDemonNight.Passive.beforeHit <- function ( _victim, _attacker, _skill, _hitInfo )
{
	try
	{
		if (_victim == null || _hitInfo == null) return;
		if (_victim.getFlags().get("BVDemon") != true) return;
		local fam = this.family(_victim);
		local lv = this.level(_victim);
		local pct = 0.0;
		if (fam == "oni") pct = lv == 3 ? 0.16 : (lv == 2 ? 0.12 : 0.08);
		if (fam == "grotesque") pct = this.mutationCharges(_victim) * (lv == 3 ? 0.05 : (lv == 2 ? 0.04 : 0.03));
		if (pct > 0.0) _hitInfo.DamageRegular = _hitInfo.DamageRegular * (1.0 - pct);

		// Всевидящее восприятие: a ranged hit that would be a head crit can be turned into a body hit.
		// skill.nut sets hitInfo.BodyDamageMult = DamageAgainstMult[bodyPart] (the crit bonus); onDamageReceived multiplies
		// the damage by it. Setting the body part to Body and the multiplier to 1.0 removes the head crit.
		if (fam == "ocular" && _skill != null && _skill.m.MaxRange >= 2 && _hitInfo.BodyPart == this.Const.BodyPart.Head)
		{
			local red = lv == 3 ? 15 : (lv == 2 ? 10 : 5);
			if (this.Math.rand(1, 100) <= red)
			{
				_hitInfo.BodyPart = this.Const.BodyPart.Body;
				_hitInfo.BodyDamageMult = 1.0;
				::logInfo("[Demon Night][Passive] Всевидящее восприятие: head crit turned into a body hit on " + _victim.getName());
			}
		}
	}
	catch (e) { ::logInfo("[Demon Night][Passive] before hit skipped: " + e); }
};

::BVDemonNight.Passive.mutationCharges <- function ( _actor )
{
	return ::BVDemonNight.Num(_actor, "BVMutCharges");
};

// After the vanilla hit: a grotesque demon that took damage gains a mutation charge (up to its maximum).
::BVDemonNight.Passive.afterHit <- function ( _victim, _attacker, _hpBefore )
{
	try
	{
		if (_victim == null || _victim.getFlags().get("BVDemon") != true) return;
		if (this.family(_victim) != "grotesque") return;
		if (_victim.getHitpoints() >= _hpBefore) return;
		local maxC = this.level(_victim) == 3 ? 4 : 3;
		local now = this.Math.min(maxC, this.mutationCharges(_victim) + 1);
		_victim.getFlags().set("BVMutCharges", now);
		::logInfo("[Demon Night][Passive] Нестабильная анатомия: " + _victim.getName() + " mutation " + now + "/" + maxC);
		::BVDemonNight.Passive.showLater("demon_passive_family_grotesque_unstable_anatomy", _victim);
	}
	catch (e) { ::logInfo("[Demon Night][Passive] after hit skipped: " + e); }
};

// Ranged defence bonus of the ocular passive (added by the demon's getDefense for ranged attacks).
::BVDemonNight.Passive.rangedDefenseBonus <- function ( _victim, _skill )
{
	try
	{
		if (_victim == null || _skill == null) return 0;
		if (this.family(_victim) != "ocular") return 0;
		if (_skill.m.MaxRange < 2) return 0;
		local lv = this.level(_victim);
		return lv == 3 ? 12 : (lv == 2 ? 8 : 5);
	}
	catch (e) { return 0; }
};
