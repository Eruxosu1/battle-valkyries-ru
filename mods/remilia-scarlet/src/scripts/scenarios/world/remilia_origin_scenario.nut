// The Remilia origin. You begin as Remilia Scarlet - the First Kindred (rank 1) - with
// the Remilia trait, the Blood pool, and the Blood Arts.
// You recruit ordinary men and, in time, turn them into your Kindred. Modelled on the Lone
// Wolf / Lone Valkyrie starting scenarios.
this.remilia_origin_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
	m = {},

	function create()
	{
		this.m.ID = "scenario.remilia_first_kindred";
		this.m.Name = "Scarlet Mist Incident";
		this.m.Description = "[p=c][img]gfx/ui/events/remilia_origin.png[/img][/p][p]You are Remilia Scarlet, mistress of the Scarlet Devil Mansion and progenitor of this vampire bloodline. Foreign battlefields are harsher than Gensokyo, but blood still answers your command. It will awaken the Red Moon, mistress of the Nightless Castle.\n\n[color=#bcad8c]Scarlet Mist Incident:[/color] Start alone as Remilia, with the Blood Pool, Blood Bags, and three combat phases.\n[color=#bcad8c]First Kindred Majesty:[/color] The First Kindred gains +30 to all attributes and grows stronger with each phase.\n[color=#bcad8c]Based on:[/color] New Company.[/p]";
		this.m.Difficulty = 2;
		this.m.Order = 13;
		this.m.IsFixedLook = true;
	}

	function isValid()
	{
		return true;
	}

	function grantFirstKindredLevels( _bro )
	{
		// Guaranteed attribute stars (talents). Set before rolling level-up values so the gains
		// reflect the stars. Any config key that isn't a real attribute name is skipped.
		try
		{
			local talents = _bro.getTalents();
			talents.resize(this.Const.Attributes.COUNT, 0);

			foreach( key, stars in ::Remilia.Config.OriginTalents )
			{
				if (key in this.Const.Attributes)
				{
					talents[this.Const.Attributes[key]] = stars;
				}
			}

			// 【不要调用 fillTalentValues()】它随机找 3 个「还是 0」的天赋槽填星，
			// 而上面已经把全部 8 个属性的星设满了 -> 永远找不到 0 -> 死循环，游戏卡在加载界面。
			// （resize(COUNT, 0) 只给新增槽位填 0，不清零已有值。）2026-07-27 实测踩过。
		}
		catch (e) { ::Remilia.log("origin talents error: " + e); }

		local targetLevel = this.Math.max(1, ::Remilia.Config.OriginStartLevel);
		_bro.m.Level = targetLevel;
		_bro.m.LevelUps = targetLevel - 1;
		_bro.m.PerkPoints = ("OriginStartPerkPoints" in ::Remilia.Config)
			? ::Remilia.Config.OriginStartPerkPoints
			: targetLevel - 1 + ::Remilia.Config.OriginExtraPerkPoints;
		_bro.m.Attributes = [];
		_bro.fillAttributeLevelUpValues(this.Const.XP.MaxLevelWithPerkpoints - 1);
		_bro.improveMood(1.5, "Awakening as the original Kindred");

		// Mark as the player character / avatar (Legends origins set both the flag and the trait).
		try { _bro.getFlags().set("IsPlayerCharacter", true); } catch (e) {}
		try
		{
			if ("Legends" in ::getroottable() && "Traits" in ::Legends && "Trait" in ::Legends && "Player" in ::Legends.Trait)
			{
				::Legends.Traits.grant(_bro, ::Legends.Trait.Player);
			}
		}
		catch (e) {}
	}

	function grantLegendPerkByName( _bro, _name )
	{
		try
		{
			if (!("Legends" in ::getroottable()) || !("Perk" in ::Legends) || !(_name in ::Legends.Perk) || ::Legends.Perk[_name] == null)
			{
				::Remilia.log("origin fixed perk missing: " + _name);
				return;
			}

			local def = ::Legends.Perk[_name];
			local perkDef = ::Const.Perks.PerkDefObjects[def];
			if (_bro.getSkills().hasSkill(perkDef.ID))
			{
				return;
			}

			if ("Perks" in ::Legends && "grant" in ::Legends.Perks)
			{
				::Legends.Perks.grant(_bro, def);
			}
			else
			{
				_bro.getSkills().add(this.new(perkDef.Script));
			}
		}
		catch (perkErr)
		{
			::Remilia.log("origin fixed perk " + _name + " error: " + perkErr);
		}
	}

	function grantFirstKindredFixedPerks( _bro )
	{
		if (!("OriginFixedPerks" in ::Remilia.Config))
		{
			return;
		}

		foreach( name in ::Remilia.Config.OriginFixedPerks )
		{
			this.grantLegendPerkByName(_bro, name);
		}
	}

	function grantLegendTraitByName( _bro, _name )
	{
		try
		{
			if (!("Legends" in ::getroottable()) || !("Trait" in ::Legends) || !(_name in ::Legends.Trait) || ::Legends.Trait[_name] == null)
			{
				::Remilia.log("origin fixed trait missing: " + _name);
				return;
			}

			local def = ::Legends.Trait[_name];
			local traitDef = ::Legends.Traits.TraitDefObjects[def];
			if (_bro.getSkills().hasSkill(traitDef.ID))
			{
				return;
			}

			if ("Traits" in ::Legends && "grant" in ::Legends.Traits)
			{
				::Legends.Traits.grant(_bro, def);
			}
			else
			{
				_bro.getSkills().add(this.new(traitDef.Script));
			}
		}
		catch (traitErr)
		{
			::Remilia.log("origin fixed trait " + _name + " error: " + traitErr);
		}
	}

	function grantFirstKindredFixedTraits( _bro )
	{
		if (!("OriginFixedTraits" in ::Remilia.Config))
		{
			return;
		}

		foreach( name in ::Remilia.Config.OriginFixedTraits )
		{
			this.grantLegendTraitByName(_bro, name);
		}
	}

	function onSpawnAssets()
	{
		local roster = this.World.getPlayerRoster();

		local bro = roster.create("scripts/entity/tactical/player");
		bro.m.HireTime = this.Time.getVirtualTimeF();
		// Second arg = _addTraits: false -> no RANDOM personality traits (we grant a fixed set below).
		bro.setStartValuesEx([::Remilia.Config.OriginBackground], false);

		// Remilia is female. Call setGender directly (do NOT gate with `"setGender" in bro` -
		// the `in` operator doesn't see class methods). 0 = male, 1 = female.
		try { bro.setGender(1, true); } catch (e) { ::Remilia.log("origin setGender error: " + e); }

		// Fixed short name + title (set after gender so a gender re-roll can't clobber it).
		try { bro.setName(::Remilia.Config.OriginName); } catch (e) { ::Remilia.log("origin setName error: " + e); }
		try { bro.setTitle(::Remilia.Config.OriginTitle); } catch (e) { ::Remilia.log("origin setTitle error: " + e); }

		bro.setPlaceInFormation(4);

		// Turn the founder into the First Kindred (rank 1) and season them.
		::Remilia.makeRemilia(bro, 1);
		this.grantFirstKindredLevels(bro);

		// Grant the guaranteed personality traits (Bright only - Night Owl / Quick removed by
		// request). Random traits were suppressed above, so this is the only personality trait
		// she starts with.
		foreach( script in ::Remilia.Config.OriginGuaranteedTraits )
		{
			try
			{
				local trait = this.new(script);
				if (!bro.getSkills().hasSkill(trait.getID()))
				{
					bro.getSkills().add(trait);
				}
			}
			catch (traitErr) { ::Remilia.log("origin trait " + script + " error: " + traitErr); }
		}

		local remiliaFixedSkills = [
			"scripts/skills/traits/remilia_night_king_trait",
			"scripts/skills/special/remilia_jigong_skill",
			"scripts/skills/special/remilia_pride_skill"
		];

		foreach( script in remiliaFixedSkills )
		{
			try
			{
				local skill = this.new(script);
				if (!bro.getSkills().hasSkill(skill.getID()))
				{
					bro.getSkills().add(skill);
				}
			}
			catch (skillErr) { ::Remilia.log("origin fixed skill " + script + " error: " + skillErr); }
		}

		this.grantFirstKindredFixedTraits(bro);
		this.grantFirstKindredFixedPerks(bro);

		// Tag her for the custom bust skin (applied only when Config.SkinEnabled is true).
		try { bro.getFlags().set("remilia.skin", "lorelei"); } catch (e) {}

		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));
		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));
		this.World.Assets.m.Money = ::Remilia.Config.OriginStartMoney;

		// DEBUG: drop a Finsterfang into the stash to test the sword before its castle exists.
		try
		{
			if (::Remilia.Config.DebugGrantFinsterfang)
			{
				this.World.Assets.getStash().add(this.new("scripts/items/weapons/remilia_finsterfang"));
				::Remilia.log("DEBUG: granted Finsterfang to starting stash");
			}
		}
		catch (e) { ::Remilia.log("finsterfang debug grant error: " + e); }

		// 蕾米莉亚开局就在队伍里，关掉她自己的入队事件。
		// 芙兰的入队事件不受影响，仍然可以正常触发。
		try { this.World.Flags.set(::Remilia.JoinEventDoneFlag, true); }
		catch (fe) { ::Remilia.log("origin close join event error: " + fe); }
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

		// Do NOT fire "event.early_access_scenario_intro" - that intro references brothers[1]/[2]
		// and would crash a lone start (same reason the Lone Valkyrie origin skips it).
		this.Time.scheduleEvent(this.TimeUnit.Real, 1000, function ( _tag )
		{
			this.Music.setTrackList(this.Const.Music.IntroTracks, this.Const.Music.CrossFadeTime);
		}, null);
	}
});
