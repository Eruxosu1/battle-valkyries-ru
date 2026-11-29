this.flandre_calm_night_event <- this.inherit("scripts/events/event", {
	m = {},

	function create()
	{
		this.m.ID = "event.flandre_calm_night";
		this.m.Title = "A Quiet Night";
		this.m.Cooldown = 0.0;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/flandre_calm_night.png[/img]{You rise in the night to add wood to the fire and find the sisters sitting on a stone at the edge of camp. Flandre rests her head on her sister's shoulder, crystal wings hanging low, quiet in a way that scarcely seems possible.\n\n%SPEECH_ON%...Nothing broke today.%SPEECH_OFF% says the younger sister.\n\n%SPEECH_ON%Mm.%SPEECH_OFF% Her sister does not look at her, merely pulling her cloak closer around them. %SPEECH_ON%Sometimes it's all right for nothing to break.%SPEECH_OFF%\n\nYou leave them undisturbed. By morning, both look more rested than usual.}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Let them be.",
					function getResult( _event )
					{
						::Flandre.applyCalmNight();
						return 0;
					}
				}
			],
			// screen 表必须自带 start，原版 setScreen() 会先调它再 buildText；
			// 缺了会抛异常，导致 { } 和 %SPEECH_ON% 原样显示。详见 flandre_hunt_night_event.nut 顶部。
			function start( _event )
			{
				try
				{
					this.List.push({
						id = 1,
						icon = "ui/icons/health.png",
						text = "Both sisters' maximum Hitpoints [color=" + ::Const.UI.Color.PositiveValue + "]+"
							+ ::Flandre.Config.CalmNightHitpointsGain + "[/color], maximum Fatigue [color="
							+ ::Const.UI.Color.PositiveValue + "]+" + ::Flandre.Config.CalmNightFatigueGain + "[/color]"
					});
				}
				catch (e) {}
			}
		});
	}

	function onUpdateScore()
	{
		try
		{
			if (!::Flandre.canFireNightEvent()) return;
			// 平静之夜必须姐姐在队；否则只会触发猎杀之夜
			if (!::Remilia.hasRemiliaInRoster()) return;
			if (::Math.rand(1, 100) > 50) return;

			this.m.Score = 100;
		}
		catch (e) { ::Flandre.log("calm night score error: " + e); }
	}

	function onPrepare()
	{
	}

});
