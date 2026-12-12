// Family passives (design doc: one innate passive per family, all demon types). Implemented here:
//   Кровавый инстинкт (carnivore): a landed melee hit gives a charge (max 3, 4 at III); the next melee attack uses the
//     charges: +5% / +7% / +8% damage per charge; charges are spent on that hit; all lost after 2 demon turns without damage.
//   Живая ткань (florid): at the start of the demon's turn it regenerates 2% / 3% / 4% of max HP (not in a cocoon).
// Not yet implemented (need the vanilla hit-info: damage type and reduction): Демоническая плоть (oni), Нестабильная
// анатомия (grotesque), Всевидящее восприятие (ocular). The fire rule for Живая ткань needs the damage type too.
::BVDemonNight.Passive <- {};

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
		::BVDemonNight.PassiveAssets.popup("demon_passive_family_carnivore_blood_instinct", _attacker);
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
