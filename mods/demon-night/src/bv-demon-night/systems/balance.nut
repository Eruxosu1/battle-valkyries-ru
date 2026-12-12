// Demon damage balance (stage 5). A demon's hit scales with the party it meets, not with a fixed table:
//   A  = average weapon damage of EVERY fighting unit of the party on the field (main-hand weapon of each);
//   each demon rolls its own base: A * U(0.70, 1.00) (so a 120 party gives 84..120 for the demon);
//   + 2.5% of the weapon damage of EVERY valkyrie of level 12+ on the field, added after the roll.
// The skill's own numbers are scaled by Power / RefAttack (RefAttack = 15), so a skill whose DmgMin is 15 hits for
// the party power itself (120 average -> about 84..120 per hit). The stage multipliers (II x1.25, III x1.5) are removed: the stage II and III
// variants carry their own numbers now.
// Valkyrie detection: BattleValkyries.isValkyrie(actor) when the Battle Valkyries API is present (log says which).
::BVDemonNight.Balance <- {
	Cache = null,
	RefAttack = 15.0,   // a skill whose DmgMin is 15 hits for the full party power; tune after the first test
	RollMin = 0.70,
	RollMax = 1.00,
	HighLevel = 12,
	Bonus = 0.015,         // 1.5% of each high-level valkyrie weapon damage
	WildBase = 0.75,       // wild demons: average minus 25%, roll 70-100 %
	WildRollMin = 0.70,
	ClanBase = 0.85,       // clan demons: average minus 15%, roll 80-100 %
	ClanRollMin = 0.80,
	NoValkyrieFactor = 0.45,
	FallbackAttack = 100.0
};

::BVDemonNight.Balance.isValkyrie <- function ( _a )
{
	try
	{
		if ("BattleValkyries" in ::getroottable() && ::BattleValkyries != null && "isValkyrie" in ::BattleValkyries)
			return ::BattleValkyries.isValkyrie(_a) == true;
	}
	catch (e) {}
	return false;
};

::BVDemonNight.Balance.weaponAvg <- function ( _a )
{
	try
	{
		local item = _a.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
		if (item == null || !("m" in item)) return 0.0;
		// Battle Brothers weapons carry RegularDamageMin/Max (the weapon refs show RegularDamageMax).
		if (item.m.rawin("RegularDamageMin") && item.m.rawin("RegularDamageMax")) return (item.m.RegularDamageMin + item.m.RegularDamageMax) * 0.5;
		if (item.m.rawin("RegularDamageMax")) return item.m.RegularDamageMax * 0.75;
		return 0.0;
	}
	catch (e) { return 0.0; }
};

// Snapshot of the player party, once per battle (reset at tactical start).
::BVDemonNight.Balance.snapshot <- function ()
{
	if (this.Cache != null) return this.Cache;
	local sumW = 0.0, n = 0, high = 0.0, nHigh = 0, valk = 0;
	try
	{
		foreach (a in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
		{
			if (!a.isAlive()) continue;
			// A = average weapon damage of EVERY fighting unit of the party on the field (valkyries and brothers).
			local w = this.weaponAvg(a);
			if (w > 0.0) { sumW += w; n++; }
			if (!this.isValkyrie(a)) continue;
			valk++;
			// The +2.5% bonus is only for valkyries of level 12 and higher.
			local lv = 1;
			try { lv = a.getLevel(); } catch (e) {}
			if (lv >= this.HighLevel) { high += this.Bonus * w; nHigh++; }
		}
	}
	catch (e) { ::logInfo("[Demon Night][Balance] party read failed: " + e); }
	// Valkyries on the field: the average weapon damage of every unit. Without valkyries: the brothers' average x 0.45.
	local attack = n > 0 ? sumW / n : this.FallbackAttack;
	if (valk == 0 && n > 0) attack = this.NoValkyrieFactor * attack;
	this.Cache = { Attack = attack, HighBonus = high, Valkyries = valk, HighLevel = nHigh };
	::logInfo("[Demon Night][Balance] party: valkyries " + valk + ", high level " + nHigh + ", attack A " + attack + ", high bonus +" + high);
	return this.Cache;
};

// Power of one demon: A * its own roll + the high-level bonus. Rolled once per demon (stored on the actor).
::BVDemonNight.Balance.powerOf <- function ( _demon )
{
	local s = this.snapshot();
	local clan = _demon.getFlags().get("BVDemonClan") != null;
	// Without valkyries the brothers' average x 0.45 is the whole base, with a 20% roll (36..45 for a 100 party).
	local noValk = s.Valkyries == 0;
	local rollMin = noValk ? 0.80 : (clan ? this.ClanRollMin : this.WildRollMin);
	if (!("BalanceRoll" in _demon.m) || _demon.m.BalanceRoll <= 0.0)
		_demon.m.BalanceRoll <- rollMin + (1.0 - rollMin) * (::Math.rand(0, 1000) / 1000.0);
	local baseMul = noValk ? 1.0 : (clan ? this.ClanBase : this.WildBase);
	return s.Attack * baseMul * _demon.m.BalanceRoll + s.HighBonus;
};

::BVDemonNight.Balance.factor <- function ( _demon )
{
	try { return this.powerOf(_demon) / this.RefAttack; }
	catch (e) { return 1.0; }
};

// Reset the party snapshot at the start of each battle (a new party, a new snapshot).
::BVDemonNight.MH.hook("scripts/states/tactical_state", function(q) {
	q.onInit = @(__original) function()
	{
		local r = __original();
		try { ::BVDemonNight.Balance.Cache = null; } catch (e) {}
		return r;
	};
});
