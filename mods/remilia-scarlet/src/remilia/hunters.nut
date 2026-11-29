// Kindred-Hunters: a vampire-hunter order that stalks the coven. On a timer (driven by the
// world-map day tick), a party of re-themed elite humans is spawned near the player and given a
// world "move" order onto the player's tile, refreshed daily so it chases the coven across the map.
// Spawned under a player-hostile faction so it engages on contact. Only one hunt exists at a time.
//
// All state lives on the PLAYER party's flags (serialised, so it survives save/load):
//   remilia.hunter_party_id   - entity id of the active hunt (0 = none)
//   remilia.hunter_last_day   - world day the last hunt was spawned (interval reference)
//   remilia.hunter_tick_day   - last world day tickHunters() did its once-a-day work

::Remilia.HunterPartyFlag <- "remilia.hunter_party_id";
::Remilia.HunterLastDayFlag <- "remilia.hunter_last_day";
::Remilia.HunterTickDayFlag <- "remilia.hunter_tick_day";
::Remilia.HunterLodgeFlag <- "remilia.hunter_lodge_id";
::Remilia.HunterLodgeDoneFlag <- "remilia.hunter_lodge_done";
::Remilia.HunterLodgeGenFlag <- "remilia.hunter_lodge_gen";
::Remilia.HunterLodgeRazedDayFlag <- "remilia.hunter_lodge_razed_day";
::Remilia.HunterLodgeInstanceFlag <- "remilia.hunter_lodge";
::Remilia.HunterLodgeStrengthFlag <- "remilia.hunter_lodge_strength";

// Living-coven summary used to scale the hunt: how many Kindred, and the LOWEST rank number among
// them (rank 1 = First Kindred = strongest, so a lower number means an elder leads the coven).
// 【2026-07-28 修复：芙兰不被算作血裔】
// isKindred() 查的是 trait.remilia，而芙兰挂的是 trait.flandre，所以她匹配不上。后果是：
//   * 「恶魔之妹」起源（队里只有芙兰）—— 她的特质每天照常调 tickHunters/tickRosenbergCastle，
//     但两个函数第一行就是 count == 0 直接 return，**永远不会有猎血者，也永远不会有废堡**。
//   * 两姐妹都在队 —— count 只数到 1，猎杀队与据点的强度都按一个血裔算。
// 设计方案 §7 写的是「二小姐在世界系统中算作血裔」，所以这是实现漏了。
//
// **只在这里放宽，不动 isKindred 本身。** isKindred 全库有 24 处引用，包括饥渴（hunger.nut）、
// 血池增益（pool_gain.nut）、血潮阶段（phases.nut）、转化（convert.nut）、吸血（lifesteal.nut）。
// 把芙兰全局并进去会让她吃到血池血潮和饥渴，而设计明确要求她「不碰血池血潮、走自己那套
// 掌中的破坏者」。所以只让世界系统认她。
::Remilia.isCovenMember <- function( _actor )
{
	if (_actor == null) return false;
	try { if (::Remilia.isKindred(_actor)) return true; }
	catch (e) {}
	// ::Flandre 在 ::Remilia 之后加载，但本函数只在 onNewDay 时运行，那时早就建好了。
	// 若命名空间不存在，下面这句会抛异常并被 catch 掉，等价于返回 false。
	try { if (::Flandre.isFlandreActor(_actor)) return true; }
	catch (e) {}
	return false;
};

::Remilia.getCovenInfo <- function()
{
	local info = { count = 0, lowestRank = 99 };
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (!bro.isAlive()) continue; } catch (e2) { continue; }
			if (!::Remilia.isCovenMember(bro)) continue;
			info.count++;
			// 芙兰没有血裔位阶，她是初代，按 rank 1 算（资历给满）。
			local r = 1;
			try { if (::Remilia.isKindred(bro)) r = ::Remilia.getKindredRank(bro); }
			catch (e3) { r = 1; }
			if (r < info.lowestRank) info.lowestRank = r;
		}
	}
	catch (e) {}
	if (info.lowestRank == 99) info.lowestRank = 1;
	return info;
};

// Pick a valid (unoccupied land) tile _min.._max tiles from an anchor tile. Returns a tile or null
// if nothing suitable turned up in a bounded number of tries.
::Remilia.findLandTileNear <- function( _anchorTile, _min, _max )
{
	local px = _anchorTile.SquareCoords.X;
	local py = _anchorTile.SquareCoords.Y;

	for( local attempt = 0; attempt < 100; attempt = ++attempt )
	{
		local x = px + ::Math.rand(-_max, _max);
		local y = py + ::Math.rand(-_max, _max);

		if (x < 2 || y < 2) continue;
		if (x >= ::Const.World.Settings.SizeX - 2 || y >= ::Const.World.Settings.SizeY - 2) continue;
		if (!::World.isValidTileSquare(x, y)) continue;

		local tile = ::World.getTileSquare(x, y);
		if (tile.Type == ::Const.World.TerrainType.Ocean) continue;
		if (tile.Type == ::Const.World.TerrainType.Shore) continue;
		if (tile.IsOccupied) continue;

		local d = tile.getDistanceTo(_anchorTile);
		if (d < _min || d > _max) continue;
		return tile;
	}
	return null;
};

// Make a lodge location visible on the world map: mark it discovered/important, force it to show
// through fog, and physically clear the fog of war around it. (setDiscovered alone leaves it hidden
// under fog - the fog uncover is the piece that actually makes the icon appear.)
::Remilia.revealLodge <- function( _loc )
{
	try { _loc.setDiscovered(true); } catch (e) {}
	try { _loc.setVisibleInFogOfWar(true); } catch (e) {}
	try { _loc.setImportant(true); } catch (e) {}
	try { ::World.uncoverFogOfWar(_loc.getTile().Pos, 250.0); } catch (e) {}
};

::Remilia.getHunterEffectiveMen <- function()
{
	local info = { roster = 0, sisters = 0, effective = 0 };
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (!bro.isAlive()) continue; } catch (e2) { continue; }

			info.roster++;

			local isSister = false;
			try { if (::Remilia.isRemiliaActor(bro)) isSister = true; } catch (e3) {}
			if (!isSister) { try { if (::Flandre.isFlandreActor(bro)) isSister = true; } catch (e4) {} }
			if (isSister) info.sisters++;
		}
	}
	catch (e) {}

	local sisterMen = 1;
	try { sisterMen = ::Remilia.Config.SisterStrengthMen; } catch (e5) { sisterMen = 1; }
	if (sisterMen < 1) sisterMen = 1;

	info.effective = info.roster + (sisterMen - 1) * info.sisters;
	return info;
};

::Remilia.markHunterChampions <- function( _rows, _count )
{
	if (_count <= 0 || _rows.len() == 0) return 0;

	local marked = 0;
	local c = ::Remilia.Config;
	try
	{
		foreach( troopName in c.HunterChampionPriority )
		{
			foreach( row in _rows )
			{
				if (marked >= _count) break;
				if (row.IsChampion) continue;
				if (row.Troop != troopName) continue;
				row.IsChampion = true;
				marked++;
			}
			if (marked >= _count) break;
		}
	}
	catch (e) {}

	foreach( row in _rows )
	{
		if (marked >= _count) break;
		if (row.IsChampion) continue;
		row.IsChampion = true;
		marked++;
	}

	return marked;
};

::Remilia.buildHunterRosterPlan <- function( _coven, _troopMult = 1.0, _maxTroops = 0, _championMult = 1.0 )
{
	local c = ::Remilia.Config;
	local eldership = c.HunterEldershipRef - _coven.lowestRank;
	if (eldership < 0) eldership = 0;

	local maxTroops = _maxTroops;
	if (maxTroops <= 0) maxTroops = c.HunterMaxTroops;

	local rows = [];
	local total = 0;
	foreach( line in c.HunterRoster )
	{
		if (!(line.Troop in ::Const.World.Spawn.Troops)) { ::Remilia.log("hunter: unknown troop " + line.Troop); continue; }
		local troopDef = ::Const.World.Spawn.Troops[line.Troop];
		local baseCount = ::Math.floor(line.Base + line.PerKindred * _coven.count + line.PerRank * eldership + 0.5);
		local count = ::Math.floor(baseCount * _troopMult + 0.5);
		for( local i = 0; i < count; i = ++i )
		{
			if (total >= maxTroops) break;
			rows.push({ Troop = line.Troop, Type = troopDef, IsChampion = false });
			total++;
		}
		if (total >= maxTroops) break;
	}

	local eff = ::Remilia.getHunterEffectiveMen();
	local every = c.HunterChampionEveryMen;
	if (every <= 0) every = 6;
	local champions = 0;
	if (eff.effective > 0)
		champions = ::Math.floor((eff.effective + every - 1).tofloat() / every.tofloat());
	if (champions < eff.sisters) champions = eff.sisters;
	if (champions < 1 && _coven.count > 0) champions = 1;
	champions = ::Math.floor(champions * _championMult + 0.5);
	if (champions > total) champions = total;
	if (champions < 0) champions = 0;
	champions = ::Remilia.markHunterChampions(rows, champions);

	return {
		Troops = rows,
		Total = total,
		Champions = champions,
		Eldership = eldership,
		RosterMen = eff.roster,
		Sisters = eff.sisters,
		EffectiveMen = eff.effective
	};
};

::Remilia.addHunterPlanTroops <- function( _entity, _plan )
{
	local c = ::Remilia.Config;
	foreach( row in _plan.Troops )
	{
		::Const.World.Common.addTroop(_entity, { Type = row.Type }, false);
		if (!row.IsChampion) continue;

		try
		{
			local troops = _entity.getTroops();
			if (troops.len() > 0)
			{
				troops[troops.len() - 1].Variant = c.HunterChampionVariant;
				local baseName = "";
				try { baseName = ::Const.Strings.EntityName[troops[troops.len() - 1].ID]; } catch (nameErr) {}
				if (baseName == null || baseName == "") baseName = row.Troop;
				troops[troops.len() - 1].Name = "Blood Hunting Champion" + baseName;
			}
		}
		catch (e) { ::Remilia.log("hunter champion mark error: " + e); }
	}
	try { _entity.updateStrength(); } catch (us) {}
};

::Remilia.applyHunterLodgeRoster <- function( _loc, _coven, _strengthMult = 1.0 )
{
	local c = ::Remilia.Config;
	::Remilia.clearWorldTroops(_loc);
	local troopMult = c.HunterLodgeTroopMult * _strengthMult;
	local championMult = c.HunterLodgeChampionMult * _strengthMult;
	local maxTroops = ::Math.floor(c.HunterMaxTroops * troopMult + 0.5);
	local plan = ::Remilia.buildHunterRosterPlan(_coven, troopMult, maxTroops, championMult);
	::Remilia.addHunterPlanTroops(_loc, plan);
	try { _loc.m.Resources = 0; } catch (e) {}
	return plan;
};

::Remilia.clearWorldTroops <- function( _entity )
{
	try
	{
		local troops = _entity.getTroops();
		while (troops.len() > 0) troops.remove(0);
		return true;
	}
	catch (e) {}

	try
	{
		_entity.m.Troops = [];
		return true;
	}
	catch (e2) {}

	return false;
};

// Raise the Hunter Lodge on the map: a re-themed, revealed bandit camp placed at range from the
// player, garrisoned by an elite human order scaled to the coven and multiplied by _strengthMult
// (used to make each successive respawned lodge tougher). Returns the location, or null.
::Remilia.spawnHunterLodge <- function( _player, _coven, _strengthMult = 1.0 )
{
	local c = ::Remilia.Config;
	local tile = ::Remilia.findLandTileNear(_player.getTile(), c.HunterLodgeDistanceMin, c.HunterLodgeDistanceMax);
	if (tile == null) { ::Remilia.log("lodge: no valid tile found"); return null; }

	local loc = null;
	try
	{
		loc = ::World.spawnLocation(c.HunterLodgeScript, tile.Coords);
		if (loc == null) { ::Remilia.log("lodge: spawnLocation returned null"); return null; }
		try { loc.m.Name = c.HunterLodgeName; } catch (e) {}
		try { loc.m.IsAttackable = true; } catch (e) {}
		try { loc.getFlags().set(::Remilia.HunterLodgeInstanceFlag, true); } catch (e) {}
		try { loc.getFlags().set(::Remilia.HunterLodgeStrengthFlag, ::Math.floor(_strengthMult * 1000.0 + 0.5)); } catch (e) {}
		// Give the camp a hostile owner faction, or it is neither hostile nor attackable.
		try
		{
			local fac = ::World.FactionManager.getFactionOfType(::Const.FactionType[c.HunterFaction]);
			fac.addSettlement(loc, false);
		}
		catch (e) { ::Remilia.log("lodge faction error: " + e); }

		// Keep the defender list as fallback metadata, but replace the actual garrison with a fixed
		// roster: the current hunt, doubled, with doubled champion count.
		try
		{
			if (c.HunterLodgeDefenders in ::Const.World.Spawn)
				loc.setDefenderSpawnList(::Const.World.Spawn[c.HunterLodgeDefenders]);
			else
				::Remilia.log("lodge: unknown defender list " + c.HunterLodgeDefenders);
		}
		catch (e) { ::Remilia.log("lodge defenders error: " + e); }
		try
		{
			local plan = ::Remilia.applyHunterLodgeRoster(loc, _coven, _strengthMult);
			::Remilia.log("Hunter Lodge garrison: " + plan.Total + " defenders, " + plan.Champions + " champions (effective " + plan.EffectiveMen + ", roster " + plan.RosterMen + ", sisters " + plan.Sisters + ")");
		}
		catch (e) { ::Remilia.log("lodge roster error: " + e); }

		::Remilia.revealLodge(loc);
		::Remilia.log("Hunter Lodge raised at " + tile.SquareCoords.X + "," + tile.SquareCoords.Y + " (fixed garrison, x" + _strengthMult + ")");
	}
	catch (e)
	{
		::Remilia.log("lodge spawn error: " + e);
		return null;
	}
	return loc;
};

// Bandit camps generate defenders from their resource table right before combat. The Hunter Lodge
// is a re-themed bandit camp, so replace that generated roster after vanilla has done its setup.
try
{
	::Remilia.MH.hook("scripts/entity/world/locations/bandit_camp_location", function(q) {
		q.onBeforeCombatStarted = @(__original) function()
		{
			local ret = __original();
			try
			{
				if (("" + this.getFlags().get(::Remilia.HunterLodgeInstanceFlag)) != "true") return ret;

				local strengthMult = 1.0;
				try
				{
					local stored = this.getFlags().getAsInt(::Remilia.HunterLodgeStrengthFlag);
					if (stored > 0) strengthMult = stored.tofloat() / 1000.0;
				}
				catch (e2) {}

				local plan = ::Remilia.applyHunterLodgeRoster(this, ::Remilia.getCovenInfo(), strengthMult);
				::Remilia.log("Hunter Lodge combat roster forced: " + plan.Total + " defenders, " + plan.Champions + " champions");
			}
			catch (e) { ::Remilia.log("lodge combat roster error: " + e); }
			return ret;
		}
	});
}
catch (e) { ::Remilia.log("lodge combat hook error: " + e); }

::Remilia.getHunterReferenceSpeed <- function( _player )
{
	if (_player == null) return null;

	local speed = null;
	try { speed = _player.getMovementSpeed(); } catch (e0) {}
	try { if (speed == null) speed = _player.getSpeed(); } catch (e1) {}
	try { if (speed == null) speed = _player.getBaseMovementSpeed(); } catch (e2) {}
	try { if (speed == null && ("m" in _player) && ("Speed" in _player.m)) speed = _player.m.Speed; } catch (e3) {}
	try { if (speed == null && ("m" in _player) && ("MovementSpeed" in _player.m)) speed = _player.m.MovementSpeed; } catch (e4) {}

	try { if (speed != null && speed > 0) return speed; } catch (e5) {}
	return null;
};

::Remilia.setTableSpeedMult <- function( _obj, _mult )
{
	try
	{
		if (_obj == null || !("m" in _obj)) return false;
		if ("SpeedMult" in _obj.m) _obj.m.SpeedMult = _mult;
		else _obj.m.SpeedMult <- _mult;
		return true;
	}
	catch (e) {}

	return false;
};

::Remilia.applyHunterOrderSpeed <- function( _order )
{
	local mult = 1.10;
	try { mult = ::Remilia.Config.HunterSpeedMult; } catch (e0) {}

	try { _order.setSpeedMult(mult); return true; } catch (e1) {}
	try { if (::Remilia.setTableSpeedMult(_order, mult)) return true; } catch (e2) {}

	return false;
};

::Remilia.applyHunterPartySpeed <- function( _party, _player = null, _logResult = false )
{
	if (_party == null) return false;

	local mult = 1.10;
	try { mult = ::Remilia.Config.HunterSpeedMult; } catch (e0) {}

	local method = "";
	local ref = ::Remilia.getHunterReferenceSpeed(_player);
	if (ref != null)
	{
		local target = ref * mult;
		try { _party.setMovementSpeed(target); method = "setMovementSpeed"; } catch (e1) {}
		try { if (method == "") { _party.setSpeed(target); method = "setSpeed"; } } catch (e2) {}
		try { if (method == "" && ("m" in _party) && ("Speed" in _party.m)) { _party.m.Speed = target; method = "m.Speed"; } } catch (e3) {}
		try { if (method == "" && ("m" in _party) && ("MovementSpeed" in _party.m)) { _party.m.MovementSpeed = target; method = "m.MovementSpeed"; } } catch (e4) {}
	}

	try { if (method == "") { _party.setSpeedMult(mult); method = "setSpeedMult"; } } catch (e5) {}
	try { if (method == "" && ::Remilia.setTableSpeedMult(_party, mult)) method = "m.SpeedMult"; } catch (e6) {}
	try { if (method == "") { local ctl = _party.getController(); ctl.setSpeedMult(mult); method = "controller.setSpeedMult"; } } catch (e7) {}

	if (_logResult)
	{
		if (method != "") ::Remilia.log("hunter speed set via " + method + " (x" + mult + ")");
		else ::Remilia.log("hunter speed: no supported speed hook found (x" + mult + ")");
	}

	return method != "";
};

// Point the given hunt party's world order at the player's current tile (called each day so it
// keeps chasing a moving target). Safe if the party is gone.
::Remilia.retargetHunterParty <- function( _party, _playerTile, _player = null )
{
	try
	{
		try { ::Remilia.applyHunterPartySpeed(_party, _player, false); } catch (sp) {}
		local c = _party.getController();
		c.clearOrders();
		local move = ::new("scripts/ai/world/orders/move_order");
		move.setDestination(_playerTile);
		try { ::Remilia.applyHunterOrderSpeed(move); } catch (os) {}
		c.addOrder(move);
	}
	catch (e) { ::Remilia.log("hunter retarget error: " + e); }
};

// Spawn one hunt near the player, scaled by the coven. Returns the party (or null on failure).
::Remilia.spawnHunterParty <- function( _player, _coven, _originTile = null )
{
	local c = ::Remilia.Config;
	// Hunts muster near their origin (the Hunter Lodge, when there is one) and then track the player
	// down; fall back to spawning near the player if no origin was given.
	local anchor = (_originTile != null) ? _originTile : _player.getTile();
	local tile = ::Remilia.findLandTileNear(anchor, c.HunterSpawnDistanceMin, c.HunterSpawnDistanceMax);
	if (tile == null) { ::Remilia.log("hunter spawn: no valid tile found"); return null; }

	local party = null;
	try
	{
		party = ::World.spawnEntity("scripts/entity/world/party", tile.Coords);
		party.setName(c.HunterName);
		party.setDescription("A group of hunters sworn to hunt down the Vampires has caught up with you. They want to burn the last Kindred too.");
		party.setFootprintType(::Const.World.FootprintsType.Mercenaries);
		party.setFaction(::World.FactionManager.getFactionOfType(::Const.FactionType[c.HunterFaction]).getID());
		try {
			party.getSprite("base").setBrush("world_base_07");
			party.getSprite("body").setBrush("figure_mercenary_0" + ::Math.rand(1, 2));
		} catch (sp) {}

		local plan = ::Remilia.buildHunterRosterPlan(_coven, 1.0, c.HunterMaxTroops, 1.0);
		::Remilia.addHunterPlanTroops(party, plan);

		// Send them at the player straight away.
		::Remilia.retargetHunterParty(party, _player.getTile(), _player);
		::Remilia.applyHunterPartySpeed(party, _player, true);
		::Remilia.log("hunt spawned: " + plan.Total + " hunters, " + plan.Champions + " champions (coven " + _coven.count + ", eldership " + plan.Eldership + ", effective " + plan.EffectiveMen + ", roster " + plan.RosterMen + ", sisters " + plan.Sisters + ") at " + tile.SquareCoords.X + "," + tile.SquareCoords.Y);
	}
	catch (e)
	{
		::Remilia.log("hunter spawn error: " + e);
		return null;
	}
	return party;
};

// Once-a-day driver. Called from every Kindred's onNewDay; self-guards so the heavy work runs once
// per world day. Retargets the active hunt and, when none is alive and the interval has elapsed,
// sends a fresh one. All timing keyed off ::World.getTime().Days (reliable on the world map).
::Remilia.tickHunters <- function()
{
	if (!::Remilia.Config.HunterEnabled) return;

	local player = null;
	try { player = ::World.State.getPlayer(); } catch (e) { return; }
	if (player == null) return;

	// State lives on the global campaign flags (::World.Flags). NOTE: the player PARTY does not
	// expose getFlags() - using it here threw and was silently swallowed by the trait's onNewDay
	// try/catch, disabling the whole hunter system. ::World.Flags is the correct campaign-wide store.
	local lf = ::World.Flags;
	local day = 0;
	try { day = ::World.getTime().Days; } catch (e) { return; }

	// Once per day only (many Kindred each fire onNewDay on the same day).
	if (day <= 0) return;
	if (lf.getAsInt(::Remilia.HunterTickDayFlag) == day) return;
	lf.set(::Remilia.HunterTickDayFlag, day);

	local coven = ::Remilia.getCovenInfo();
	if (coven.count == 0) return;   // no Kindred, no hunt

	// First time we ever run: normally anchor the interval to "now" so the first hunt comes later,
	// not instantly. The fast-start test toggle makes a new campaign spawn the first party on the
	// first daily tick with a coven, usually day 2.
	if (("" + lf.get(::Remilia.HunterLastDayFlag)) == "false")
	{
		if (("HunterTestFastStart" in ::Remilia.Config) && ::Remilia.Config.HunterTestFastStart)
		{
			lf.set(::Remilia.HunterLastDayFlag, day - ::Remilia.Config.HunterSpawnIntervalDays);
		}
		else
		{
			lf.set(::Remilia.HunterLastDayFlag, day);
			return;
		}
	}

	// Where fresh hunts muster from. Defaults to the player (Phase-1 behaviour / lodge disabled), but
	// becomes the Hunter Lodge's tile when one stands, so hunts emanate from the lodge and track you.
	local huntOrigin = player.getTile();

	// The Hunter Lodge gates everything: no lodge -> no hunts. The first lodge rises at once; after
	// the player razes one, a tougher lodge rises after a cooldown (unless respawn is disabled).
	local useLodgeGate = ::Remilia.Config.HunterLodgeEnabled;
	local continueAfterTestLodgeSpawn = false;
	try
	{
		continueAfterTestLodgeSpawn = ("HunterTestFastStart" in ::Remilia.Config) && ::Remilia.Config.HunterTestFastStart;
		if (("HunterTestBypassLodge" in ::Remilia.Config) && ::Remilia.Config.HunterTestBypassLodge)
		{
			useLodgeGate = false;
		}
	}
	catch (e) {}

	if (useLodgeGate)
	{
		// With respawn off, a single razed lodge ends the hunts for good.
		if (!::Remilia.Config.HunterLodgeRespawn && lf.getAsInt(::Remilia.HunterLodgeDoneFlag) == 1) return;

		local lodgeId = lf.getAsInt(::Remilia.HunterLodgeFlag);
		local lodge = null;
		local lodgeAlive = false;
		if (lodgeId != 0)
		{
			try { lodge = ::World.getEntityByID(lodgeId); } catch (e) { lodge = null; }
			try { lodgeAlive = (lodge != null && !lodge.isNull() && lodge.isAttackable()); }
			catch (e) { lodgeAlive = (lodge != null); }
		}

		if (lodgeAlive)
		{
			::Remilia.revealLodge(lodge);   // keep it visible; fall through to the hunt logic below
			try { huntOrigin = lodge.getTile(); } catch (e) {}   // hunts muster from the lodge
		}
		else
		{
			if (lodgeId != 0)
			{
				// The lodge stood and is now gone -> the player razed it. Record it and stop hunts.
				lf.set(::Remilia.HunterLodgeFlag, 0);
				lf.set(::Remilia.HunterLodgeRazedDayFlag, day);
				local gen = lf.getAsInt(::Remilia.HunterLodgeGenFlag) + 1;
				lf.set(::Remilia.HunterLodgeGenFlag, gen);
				if (!::Remilia.Config.HunterLodgeRespawn) lf.set(::Remilia.HunterLodgeDoneFlag, 1);
				::Remilia.log("Hunter Lodge destroyed (" + gen + " razed so far).");
				return;
			}

			// No lodge right now: raise the first immediately, later ones after the cooldown.
			local gen = lf.getAsInt(::Remilia.HunterLodgeGenFlag);
			local raise = false;
			if (gen == 0)
			{
				raise = true;
			}
			else if (::Remilia.Config.HunterLodgeRespawn)
			{
				local razedDay = lf.getAsInt(::Remilia.HunterLodgeRazedDayFlag);
				if (day - razedDay >= ::Remilia.Config.HunterLodgeRespawnCooldownDays) raise = true;
			}

			if (raise)
			{
				// Each successive lodge is HunterLodgeStrengthMult times tougher, capped.
				local mult = 1.0;
				for( local i = 0; i < gen; i = ++i ) mult *= ::Remilia.Config.HunterLodgeStrengthMult;
				if (mult > ::Remilia.Config.HunterLodgeStrengthMaxMult) mult = ::Remilia.Config.HunterLodgeStrengthMaxMult;
				local newLodge = ::Remilia.spawnHunterLodge(player, coven, mult);
				if (newLodge != null)
				{
					lf.set(::Remilia.HunterLodgeFlag, newLodge.getID());
					if (continueAfterTestLodgeSpawn)
					{
						try { huntOrigin = newLodge.getTile(); } catch (e) {}
					}
					else
					{
						return;
					}
				}
				else
				{
					return;
				}
			}
			else
			{
				return;
			}
		}
	}

	// If a hunt is already out and alive, just keep it chasing.
	local activeId = lf.getAsInt(::Remilia.HunterPartyFlag);
	if (activeId != 0)
	{
		local active = null;
		try { active = ::World.getEntityByID(activeId); } catch (e) { active = null; }
		local alive = false;
		try { alive = (active != null && !active.isNull() && active.isAlive()); } catch (e) { alive = (active != null); }
		if (alive)
		{
			::Remilia.retargetHunterParty(active, player.getTile(), player);
			return;
		}
		lf.set(::Remilia.HunterPartyFlag, 0);   // previous hunt is gone
	}

	// No active hunt: send a fresh one once the interval has passed since the last spawn.
	local last = lf.getAsInt(::Remilia.HunterLastDayFlag);
	if (day - last >= ::Remilia.Config.HunterSpawnIntervalDays)
	{
		local party = ::Remilia.spawnHunterParty(player, coven, huntOrigin);
		if (party != null)
		{
			lf.set(::Remilia.HunterPartyFlag, party.getID());
			lf.set(::Remilia.HunterLastDayFlag, day);
		}
	}
};
