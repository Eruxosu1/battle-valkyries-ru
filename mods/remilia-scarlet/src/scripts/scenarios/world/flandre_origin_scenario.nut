// 起源「恶魔之妹」：以芙兰朵露独自开局。
//
// 机制上不做任何改动——她和入队获得的芙兰是同一套构建逻辑（::Flandre.makeFlandre），
// 区别只在于开局就在队伍里，且开局时关闭她自己的入队事件。
// 大小姐的入队事件不受影响，仍然可以正常触发。
this.flandre_origin_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
	m = {},

	function create()
	{
		this.m.ID = "scenario.flandre_devil_sister";
		this.m.Name = "The Devil's Sister";
		this.m.Description = "[p=c][img]gfx/ui/events/flandre_origin.png[/img][/p][p]You are Flandre Scarlet, the resident of the Scarlet Devil Mansion's basement. For four hundred and ninety-five years, you have counted every crack in the ceiling.\n\nYour sister says that things outside break when touched. Now you have come out, not for revenge, but to see with your own eyes what \"breaks at a touch\" truly means.\n\n[color=#bcad8c]The Devil's Sister:[/color] Start alone as Flandre. She never wavers and is immune to all morale changes.\n[color=#bcad8c]Forbidden Destruction Impulse:[/color] Remove all armor and weapons to double maximum Hitpoints, gain Action Points, and unlock her unique abilities.\n[color=#bcad8c]Destroyer in Her Palm:[/color] If she goes too long without destroying anything, that urge begins to consume her instead.\n[color=#bcad8c]Based on:[/color] New Company.[/p]";
		this.m.Difficulty = 2;
		this.m.Order = 14;
		this.m.IsFixedLook = true;
	}

	function isValid()
	{
		return true;
	}

	function onSpawnAssets()
	{
		local roster = this.World.getPlayerRoster();

		local bro = roster.create("scripts/entity/tactical/player");
		::Flandre.makeFlandre(bro);

		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));
		this.World.Assets.getStash().add(this.new("scripts/items/supplies/ground_grains_item"));

		try { this.World.Assets.m.Money = ::Remilia.Config.OriginStartMoney; } catch (e) {}

		// 开局就在队伍里了，关掉她自己的入队事件。大小姐那边不动。
		::Flandre.closeJoinEvent();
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

		// 不触发 "event.early_access_scenario_intro"：那个开场白引用 brothers[1]/[2]，
		// 单人开局会直接崩（独狼起源同理跳过）。
		this.Time.scheduleEvent(this.TimeUnit.Real, 1000, function ( _tag )
		{
			this.Music.setTrackList(this.Const.Music.IntroTracks, this.Const.Music.CrossFadeTime);
		}, null);
	}
});
