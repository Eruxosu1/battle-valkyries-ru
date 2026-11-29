this.remilia_join_event <- this.inherit("scripts/events/event", {
	m = {
		Dude = null
	},

	function create()
	{
		this.m.ID = "event.remilia_join";
		this.m.Title = "Descent of the Scarlet Mist";
		this.m.Cooldown = 0.0;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/remilia_join.png[/img]{The chill before dawn runs deep as you sit by a dim campfire, reviewing yesterday's ledger. The night has not yet fully receded when thick red mist rolls over the edge of camp without warning, carrying a faintly sweet scent of blood. You tighten your grip on the weapon at your side and scan the darkness.\n\nA petite figure emerges from the fog and stops at the edge of the wavering firelight. She looks like a young girl, yet a pair of black bat wings unfurls from her back. %SPEECH_ON%Listen well, mortal. I am Remilia Scarlet, mistress of the Scarlet Devil Mansion.%SPEECH_OFF% She steps forward, and the invisible pressure nearly steals your breath. %SPEECH_ON%If you can provide me an endless supply of blood, along with victories less likely to put me to sleep, I may deign to travel with your company and pass some of my long, tedious time.%SPEECH_OFF%}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Welcome aboard.",
					function getResult( _event )
					{
						this.World.Flags.set(::Remilia.JoinEventDoneFlag, true);
						this.World.getPlayerRoster().add(_event.m.Dude);
						this.World.getTemporaryRoster().clear();
						_event.m.Dude.onHired();
						_event.m.Dude = null;
						return 0;
					}
				},
				{
					Text = "\"We have no need for a dangerous vampire.\"",
					function getResult( _event )
					{
						this.World.Flags.set(::Remilia.JoinEventDoneFlag, true);
						this.World.getTemporaryRoster().clear();
						_event.m.Dude = null;
						return 0;
					}
				}
			],
			function start( _event )
			{
				local roster = this.World.getTemporaryRoster();
				_event.m.Dude = roster.create("scripts/entity/tactical/player");
				::Remilia.prepareJoinRemilia(_event.m.Dude);
				this.Characters.push(_event.m.Dude.getImagePath());
			}
		});
	}

	function onUpdateScore()
	{
		try
		{
			if (this.World.Flags.get(::Remilia.JoinEventDoneFlag))
			{
				return;
			}

			if (::Remilia.hasRemiliaInRoster())
			{
				this.World.Flags.set(::Remilia.JoinEventDoneFlag, true);
				return;
			}

			if (this.World.getPlayerRoster().getSize() >= this.World.Assets.getBrothersMax())
			{
				return;
			}

			// Test build: outscore ordinary events as soon as the world event system is allowed to fire.
			this.m.Score = 1000000;
		}
		catch (e) { ::Remilia.log("join event score error: " + e); }
	}

	function onPrepare()
	{
	}

	function onPrepareVariables( _vars )
	{
	}

	function onClear()
	{
		this.World.getTemporaryRoster().clear();
		this.m.Dude = null;
	}
});