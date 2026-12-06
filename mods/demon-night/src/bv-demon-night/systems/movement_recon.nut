// Stage 3 reconnaissance (movement skills, TACTICS section 19). Runs once in the training battle only.
// Answers two questions in the log:
//  1) does setTile() on a free adjacent tile change the demon's action points?
//  2) what does setTile() do when the target tile holds a company unit (refused, swap, or error)?
// Nothing here is a skill: it only moves one demon and logs what happened.
::BVDemonNight.MovementRecon <- {
	Done = false,

	function ap( _unit )
	{
		try { return _unit.getActionPoints(); } catch (e) {}
		try { return _unit.getCurrentProperties().ActionPoints; } catch (e) {}
		return "n/a";
	},

	function neighbours( _tile )
	{
		local out = [];
		for (local dir = 0; dir < 6; dir++)
		{
			try
			{
				if (_tile.hasNextTile(dir)) out.push(_tile.getNextTile(dir));
			}
			catch (e) {}
		}
		return out;
	},

	function runTraining()
	{
		if (this.Done || !::BVDemonNight.Config.MovementRecon) return;
		this.Done = true;
		local demons = [];
		local company = [];
		try
		{
			demons = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Undead);
			company = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player);
		}
		catch (e) { ::logInfo("[Demon Night][MoveRecon] cannot list units: " + e); return; }
		if (demons.len() == 0) { ::logInfo("[Demon Night][MoveRecon] no demons on the field"); return; }
		local d = demons[0];
		local from = d.getTile();
		::logInfo("[Demon Night][MoveRecon] demon=" + d.getName() + " tile=" + from.Coords.X + "," + from.Coords.Y + " AP before=" + this.ap(d));

		// Test 1: a free adjacent tile.
		local free = null;
		foreach (t in this.neighbours(from))
		{
			if (t.IsEmpty) { free = t; break; }
		}
		if (free != null)
		{
			local apBefore = this.ap(d);
			local ok = true;
			try { d.setTile(free); } catch (e) { ok = false; ::logInfo("[Demon Night][MoveRecon] test1 setTile error: " + e); }
			::logInfo("[Demon Night][MoveRecon] test1 free tile ok=" + ok + " now at " + d.getTile().Coords.X + "," + d.getTile().Coords.Y + " AP " + apBefore + " -> " + this.ap(d));
		}
		else
		{
			::logInfo("[Demon Night][MoveRecon] test1 skipped: no free adjacent tile");
		}

		// Setup for test 2: if no company unit is adjacent, walk the demon to a free tile next to one (logged).
		local adjacentToCompany = false;
		foreach (u in company)
		{
			foreach (t in this.neighbours(d.getTile()))
			{
				if (!t.IsEmpty && t.getEntity() == u) adjacentToCompany = true;
			}
		}
		if (!adjacentToCompany && company.len() > 0)
		{
			foreach (t in this.neighbours(company[0].getTile()))
			{
				if (t.IsEmpty)
				{
					try { d.setTile(t); ::logInfo("[Demon Night][MoveRecon] setup: demon moved next to " + company[0].getName() + " at " + t.Coords.X + "," + t.Coords.Y); } catch (e) { ::logInfo("[Demon Night][MoveRecon] setup error: " + e); }
					break;
				}
			}
		}

		// Test 2: an adjacent tile held by a company unit.
		local occupiedBy = null;
		local occTile = null;
		foreach (u in company)
		{
			foreach (t in this.neighbours(d.getTile()))
			{
				if (!t.IsEmpty) { occupiedBy = u; occTile = t; break; }
			}
			if (occupiedBy != null) break;
		}
		if (occTile != null)
		{
			// Known from the first run: setTile onto an occupied tile STACKS both units on that tile (no refusal).
			// So test 2 is no longer executed. The movement skill must check IsEmpty before every move.
			::logInfo("[Demon Night][MoveRecon] test2 not executed: setTile does not check occupancy (stacking seen in run 2); skills must check IsEmpty");
			return;
			local before = d.getTile();
			local apBefore = this.ap(d);
			local ok = true;
			try { d.setTile(occTile); } catch (e) { ok = false; ::logInfo("[Demon Night][MoveRecon] test2 setTile error: " + e); }
			local after = d.getTile();
			::logInfo("[Demon Night][MoveRecon] test2 occupied tile ok=" + ok + " demon " + before.Coords.X + "," + before.Coords.Y + " -> " + after.Coords.X + "," + after.Coords.Y + " target held by " + occupiedBy.getName() + " at " + occTile.Coords.X + "," + occTile.Coords.Y + " unit now at " + occupiedBy.getTile().Coords.X + "," + occupiedBy.getTile().Coords.Y + " AP " + apBefore + " -> " + this.ap(d));
		}
		else
		{
			::logInfo("[Demon Night][MoveRecon] test2 skipped: no company unit adjacent to the demon");
		}
	}
};
