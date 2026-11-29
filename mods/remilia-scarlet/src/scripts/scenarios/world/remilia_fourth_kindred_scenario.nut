// The challenge origin: "The Fourth Kindred". A Lone-Wolf-style start as a lesser Kindred (rank 4)
// - a random character (random-looking Wandering Kindred), alone, weaker than the elders and with
// no one to keep their Hunger in check. Self-contained (inherits starting_scenario directly) so it
// doesn't depend on the First Kindred scenario's load order.
this.remilia_fourth_kindred_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
	m = {},

	function create()
	{
		this.m.ID = "scenario.remilia_fourth_kindred";
		this.m.Name = "Fourth-Generation Kindred";
		this.m.Description = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]You are no elder, only a fourth-generation Kindred, turned by another and abandoned to the long night. You have hunger and a handful of Blood Arts, but none of a First Kindred's power and no elder nearby to restrain your bloodlust.\n\n[color=#bcad8c]Fourth-Generation Kindred:[/color] Start alone as a low-ranking bloodfiend with weaker attributes and only basic Blood Arts. Severe hunger can drive you into a blood frenzy.\n[color=#bcad8c]Lone Start:[/color] A random level-4 character with 3 perk points, alone.\n[color=#bcad8c]For those seeking a harsher road.[/color][/p]";
		this.m.Difficulty = 3;
		this.m.Order = 14;
		this.m.IsFixedLook = false;
	}

	function isValid()
	{
		return false;
	}

	function onSpawnAssets()
	{
		local roster = this.World.getPlayerRoster();

		local bro = roster.create("scripts/entity/tactical/player");
		bro.m.HireTime = this.Time.getVirtualTimeF();
		// Random traits ON (a random person) - unlike the First Kindred's fixed set.
		bro.setStartValuesEx([::Remilia.Config.OriginFourthBackground]);
		bro.setPlaceInFormation(4);

		// A lesser Kindred (rank 4): trait/arts/hunger, no Ancestral, no skin.
		::Remilia.makeRemilia(bro, ::Remilia.Config.OriginFourthRank);

		// Lone-Wolf-style levels: level 4 with the 3 perk points from those levels.
		local level = this.Math.max(1, ::Remilia.Config.OriginFourthLevel);
		bro.m.Level = level;
		bro.m.LevelUps = level - 1;
		bro.m.PerkPoints = level - 1;
		bro.m.Attributes = [];
		bro.fillAttributeLevelUpValues(this.Const.XP.MaxLevelWithPerkpoints - 1);
		bro.improveMood(1.0, "Awakened as low-level Kindred");

		// Set the BASE attributes so the FINAL character sheet (base + Kindred trait rank bonus, + the
		// family trait's +5 Melee Skill/Defense) reads roughly the configured ranges. Done last so
		// it overrides the level-up fill. Floors keep it valid.
		try
		{
			local kb = ::Remilia.getKindredStatBonus(bro);
			local A = ::Remilia.Config.OriginFourthAttributes;
			local bp = bro.getBaseProperties();
			bp.Hitpoints     = this.Math.max(1,  this.Math.rand(A.Hitpoints[0],     A.Hitpoints[1])     - kb);
			bp.MeleeSkill    = this.Math.max(1,  this.Math.rand(A.MeleeSkill[0],    A.MeleeSkill[1])    - kb - 5);
			bp.RangedSkill   = this.Math.max(1,  this.Math.rand(A.RangedSkill[0],   A.RangedSkill[1])   - kb);
			bp.MeleeDefense  = this.Math.max(0,  this.Math.rand(A.MeleeDefense[0],  A.MeleeDefense[1])  - kb - 5);
			bp.RangedDefense = this.Math.max(0,  this.Math.rand(A.RangedDefense[0], A.RangedDefense[1]) - kb);
			bp.Stamina       = this.Math.max(1,  this.Math.rand(A.Stamina[0],       A.Stamina[1])       - kb);
			bp.Bravery       = this.Math.max(1,  this.Math.rand(A.Bravery[0],       A.Bravery[1])       - kb);
			bp.Initiative    = this.Math.max(1,  this.Math.rand(A.Initiative[0],    A.Initiative[1])    - kb);
			bro.setHitpoints(bro.getHitpointsMax());
		}
		catch (e) { ::Remilia.log("fourth kindred attributes error: " + e); }

		// Mark as the player character / avatar.
		try { bro.getFlags().set("IsPlayerCharacter", true); } catch (e) {}
		try
		{
			if ("Legends" in ::getroottable() && "Traits" in ::Legends && "Trait" in ::Legends && "Player" in ::Legends.Trait)
			{
				::Legends.Traits.grant(bro, ::Legends.Trait.Player);
			}
		}
		catch (e) {}

		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));
		this.World.Assets.m.Money = ::Remilia.Config.OriginFourthMoney;
	}

	function onSpawnPlayer()
	{
		local randomVillage;

		for( local i = 0; i != this.World.EntityManager.getSettlements().len(); i = ++i )
		{
			randomVillage = this.World.EntityManager.getSettlements()[i];

			if (!randomVillage.isMilitary() && !randomVillage.isIsolatedFromRoads() && randomVillage.getSize() >= 3 && !randomVillage.isSouthern())
			{
				break;
			}
		}

		local randomVillageTile = randomVillage.getTile();
		local navSettings = this.World.getNavigator().createSettings();
		navSettings.ActionPointCosts = this.Const.World.TerrainTypeNavCost_Flat;

		do
		{
			local x = this.Math.rand(this.Math.max(2, randomVillageTile.SquareCoords.X - 4), this.Math.min(this.Const.World.Settings.SizeX - 2, randomVillageTile.SquareCoords.X + 4));
			local y = this.Math.rand(this.Math.max(2, randomVillageTile.SquareCoords.Y - 4), this.Math.min(this.Const.World.Settings.SizeY - 2, randomVillageTile.SquareCoords.Y + 4));

			if (!this.World.isValidTileSquare(x, y))
			{
			}
			else
			{
				local tile = this.World.getTileSquare(x, y);

				if (tile.Type == this.Const.World.TerrainType.Ocean || tile.Type == this.Const.World.TerrainType.Shore || tile.IsOccupied)
				{
				}
				else if (tile.getDistanceTo(randomVillageTile) <= 1)
				{
				}
				else
				{
					local path = this.World.getNavigator().findPath(tile, randomVillageTile, navSettings, 0);

					if (!path.isEmpty())
					{
						randomVillageTile = tile;
						break;
					}
				}
			}
		}
		while (1);

		this.World.State.m.Player = this.World.spawnEntity("scripts/entity/world/player_party", randomVillageTile.Coords.X, randomVillageTile.Coords.Y);
		this.World.getCamera().setPos(this.World.State.m.Player.getPos());

		this.Time.scheduleEvent(this.TimeUnit.Real, 1000, function ( _tag )
		{
			this.Music.setTrackList(this.Const.Music.IntroTracks, this.Const.Music.CrossFadeTime);
		}, null);
	}
});

