// 起源「红魔馆来客」：姐妹俩同时开局。
//
// 机制上不做任何改动——蕾米莉亚走 ::Remilia.makeRemilia 那套，芙兰朵露走
// ::Flandre.makeFlandre 那套，与各自单独开局时完全一致。
// 两人都在队伍里，所以两个入队事件都在开局时关闭。
this.scarlet_sisters_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
	m = {},

	function create()
	{
		this.m.ID = "scenario.scarlet_sisters";
		this.m.Name = "Visitors from the Scarlet Devil Mansion";
		this.m.Description = "[p=c][img]gfx/ui/events/scarlet_sisters_origin.png[/img][/p][p]Red mist spills across a foreign border as the two mistresses of the Scarlet Devil Mansion step out together. The elder sister seeks victories less likely to bore her; the younger wants to see what it means for something to \"break at a touch.\"\n\n[color=#bcad8c]Visitors from the Scarlet Devil Mansion:[/color] Start with Remilia and Flandre.\n[color=#bcad8c]Elder Sister:[/color] The Blood Pool, Blood Bags, and three combat phases; blood awakens the Red Moon.\n[color=#bcad8c]Younger Sister:[/color] Never wavers, and her destructive power is unlocked only by removing equipment.\n[color=#bcad8c]Based on:[/color] New Company.[/p]";
		this.m.Difficulty = 2;
		this.m.Order = 12;
		this.m.IsFixedLook = true;
	}

	function isValid()
	{
		return true;
	}

	// 蕾米莉亚的构建：与她自己的起源保持一致（同样的背景、等级、固定技能与特质）。
	function spawnRemilia( _roster )
	{
		local bro = _roster.create("scripts/entity/tactical/player");
		bro.m.HireTime = this.Time.getVirtualTimeF();
		bro.setStartValuesEx([::Remilia.Config.OriginBackground], false);

		try { bro.setGender(1, true); } catch (e) {}
		try { bro.setName(::Remilia.Config.OriginName); } catch (e) {}
		try { bro.setTitle(::Remilia.Config.OriginTitle); } catch (e) {}
		bro.setPlaceInFormation(4);

		::Remilia.makeRemilia(bro, ::Remilia.Config.RemiliaRank);

		// 等级与天赋：复用大小姐入队事件那条路径，与她的起源等价。
		try { ::Remilia.grantJoinRemiliaLevels(bro); } catch (e) { ::Remilia.log("sisters remilia levels error: " + e); }

		foreach( script in ::Remilia.Config.OriginGuaranteedTraits )
		{
			try
			{
				local trait = this.new(script);
				if (!bro.getSkills().hasSkill(trait.getID())) bro.getSkills().add(trait);
			}
			catch (traitErr) { ::Remilia.log("sisters trait " + script + " error: " + traitErr); }
		}

		local fixedSkills = [
			"scripts/skills/traits/remilia_night_king_trait",
			"scripts/skills/special/remilia_jigong_skill",
			"scripts/skills/special/remilia_pride_skill"
		];

		foreach( script in fixedSkills )
		{
			try
			{
				local skill = this.new(script);
				if (!bro.getSkills().hasSkill(skill.getID())) bro.getSkills().add(skill);
			}
			catch (skillErr) { ::Remilia.log("sisters fixed skill " + script + " error: " + skillErr); }
		}

		try { bro.getFlags().set("remilia.skin", "lorelei"); } catch (e) {}
		try { bro.getSkills().update(); } catch (e) {}
		try { if ("refreshSkinForActor" in ::Remilia) ::Remilia.refreshSkinForActor(bro, true); } catch (e) {}

		return bro;
	}

	function onSpawnAssets()
	{
		local roster = this.World.getPlayerRoster();

		try { this.spawnRemilia(roster); }
		catch (e) { ::Remilia.log("sisters spawn Remilia error: " + e); }

		try { ::Flandre.makeFlandre(roster.create("scripts/entity/tactical/player")); }
		catch (e2) { ::Flandre.log("sisters spawn Flandre error: " + e2); }

		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));
		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));

		try { this.World.Assets.m.Money = ::Remilia.Config.OriginStartMoney; } catch (e) {}

		// 姐妹俩都在队伍里了，两个入队事件都关掉。
		::Flandre.closeJoinEvent();
		::Flandre.closeRemiliaJoinEvent();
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

		// 同样不触发 early_access_scenario_intro：它引用 brothers[1]/[2]，两人开局也不安全。
		this.Time.scheduleEvent(this.TimeUnit.Real, 1000, function ( _tag )
		{
			this.Music.setTrackList(this.Const.Music.IntroTracks, this.Const.Music.CrossFadeTime);
		}, null);
	}
});
