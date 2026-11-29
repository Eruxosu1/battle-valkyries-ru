// Feeds the shared Blood pool from two events:
//   * an enemy dying during the battle (+Config.BloodPerKill)
//   * the battle ending (reset the pool back to 0 for next time)
// Bleed-damage feeding lives in the bleed effect itself (remilia_bleed_effect.nut).

// +blood whenever a hostile actor dies.
::Remilia.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onDeath = @(__original) function( _killer, _skill, _tile, _fatalityType )
	{
		__original(_killer, _skill, _tile, _fatalityType);

		try
		{
			// Check isKindred FIRST: a Kindred that dies while FRENZIED is on the Beasts faction,
			// so a faction-only check would mistake it for an enemy and skip succession/grief.
			if (::Remilia.isKindred(this))
			{
				local h = 0; try { h = ::Remilia.getHunger(this); } catch (he) {}

				try { ::Remilia.markSiredSlotReserved(this); } catch (se) {}
				try { ::Remilia.applyGriefToAncestors(this); } catch (ge) {}
			}
			else if (this.getSkills().hasSkill("effects.remilia_blood_bag"))
			{
				// Explicit blood-bag refund: if an enemy destroys the thrall, its spilled blood
				// feeds the pool. Player cleanup / battle-end despawn has no killer and gives no blood.
				if (_killer != null
					&& _killer.getFaction() != ::Const.Faction.Player
					&& _killer.getFaction() != ::Const.Faction.PlayerAnimals)
				{
					::Remilia.addPool(::Remilia.Config.BloodPerKill);
				}
			}
			else if (this.getFaction() != ::Const.Faction.Player && this.getFaction() != ::Const.Faction.PlayerAnimals)
			{
				// A real enemy died: feed the shared pool + sate all lesser Kindred.
				::Remilia.addPool(::Remilia.Config.BloodPerKill);
				try
				{
					::Remilia.feedAllKindred(::Remilia.Config.HungerPerKill);
				}
				catch (fe) {}
			}
		}
		catch (e)
		{
			::Remilia.log("kill blood error: " + e);
		}
	}
});

// Reset the pool when the battle ends, so the next battle starts fresh at 0.
::Remilia.MH.hook("scripts/states/tactical_state", function(q) {
	q.onBattleEnded = @(__original) function()
	{
		// Kill any Blood Bag husks BEFORE the base victory/loot pass. Legends' gatherLoot has a
		// branch for a LIVING PlayerAnimals ZombieYeoman (which our raised husk is) that reads an
		// undefined `items` and crashes -> the battle never finishes and you're stuck in combat.
		// A dead husk fails that branch's `!isEntityNullOrDead` guard, so it's skipped safely.
		try
		{
			// Collect first, THEN kill: die() moves the entity out of the instances arrays, so
			// killing mid-iteration would skip the next husk (leaving a live one -> crash again).
			local husks = [];
			foreach( instances in ::Tactical.Entities.getAllInstances() )
			{
				foreach( e in instances )
				{
					try
					{
						if (e != null && e.isAlive() && e.getSkills().hasSkill("effects.remilia_blood_bag"))
						{
							husks.push(e);
						}
					}
					catch (inner) {}
				}
			}

			// Coven feeding: every Blood Bag still standing sates the whole coven (so a Kindred who
			// landed no kills - e.g. a higher Kindred took them all - can still be fed).
			if (husks.len() > 0)
			{
				try
				{
					local relief = husks.len() * ::Remilia.Config.BloodBagHungerRelief;
					if (::World != null && ::World.getPlayerRoster() != null)
					{
						foreach( bro in ::World.getPlayerRoster().getAll() )
						{
							if (bro != null && ::Remilia.isHungerKindred(bro))
							{
								::Remilia.feedKindred(bro, relief);
							}
						}
					}
				}
				catch (re) { ::Remilia.log("blood bag hunger relief error: " + re); }
			}

			foreach( h in husks )
			{
				try { h.die(); } catch (de) {}
			}
		}
		catch (e) { ::Remilia.log("blood bag cleanup error: " + e); }

		__original();

		try { ::Remilia.clearAllSiredSlotReservations(); }
		catch (e) { ::Remilia.log("sired slot cleanup error: " + e); }

		try { ::Remilia.resetPool(); }
		catch (e) { ::Remilia.log("pool reset error: " + e); }
	}
});

