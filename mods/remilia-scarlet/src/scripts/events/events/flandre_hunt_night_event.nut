// 猎杀之夜。
//
// 【2026-07-28 修复：文本原样显示 { 和 %SPEECH_ON%】
// 原版 event.nut 的 setScreen() 是这个顺序：
//     this.m.ActiveScreen.start(this);
//     this.m.ActiveScreen.Text = this.buildText(this.m.ActiveScreen.Text);
// screen 表**必须自带 start 函数**。原版每个事件的每个 screen 都写了 `function start( _event )`，
// 我们这两个夜晚事件漏了，于是 start(this) 抛异常 -> 下一行的 buildText 根本没执行 ->
// %SPEECH_ON% / %SPEECH_OFF% 没被替换成引号色标，{ } 也没被模板解析，全部原样打到屏幕上。
// （选项按钮还在，是因为 Options 在 start() 之前就已经 clone 好了。）
//
// 所以：**本 mod 以后新增的每一个 screen 都必须写 function start( _event )，哪怕是空的。**
this.flandre_hunt_night_event <- this.inherit("scripts/events/event", {
	m = {},

	function create()
	{
		this.m.ID = "event.flandre_hunt_night";
		this.m.Title = "A Night of the Hunt";
		this.m.Cooldown = 0.0;

		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/flandre_hunt_night.png[/img]{In the middle of the night, there is an empty place in camp.\n\nFollowing the trail, you soon find Flandre crouched in a patch of flattened grass, the crystals on her wings scattering moonlight everywhere. She turns at the sound of your footsteps, something smeared across her face, smiling brightly.\n\n%SPEECH_ON%Look, I found one that moves.%SPEECH_OFF%\n\nShe offers you something from her hand. You do not reach for it at once.}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Take it.",
					function getResult( _event )
					{
						return ::Flandre.resolveHuntNight();
					}
				}
			],
			function start( _event )
			{
			}
		});

		// ---- B：她猎的是自己人 ----
		this.m.Screens.push({
			ID = "B",
			Text = "{Only when you take it do you see what it is.\n\n%SPEECH_ON%He kept looking at me.%SPEECH_OFF% she says as though it were obvious. %SPEECH_ON%Then he started moving, so I... made him stop moving.%SPEECH_OFF%\n\nAt dawn, one person is missing from the roll call. No one asks who did it. Everyone is looking at those lowered crystal wings.}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Say nothing.",
					function getResult( _event )
					{
						return 0;
					}
				}
			],
			function start( _event )
			{
				try
				{
					local name = ::Flandre.HuntResult.Detail;
					if (name != "")
					{
						this.List.push({
							id = 1,
							icon = "ui/icons/days_wounded.png",
							text = "[color=#bf3131]" + name + " never returned[/color]"
						});
					}
				}
				catch (e) {}
			}
		});

		// ---- C：红装 ----
		this.m.Screens.push({
			ID = "C",
			Text = "{It is clearly not something taken from a beast. Blood obscures it, but you recognize the craftsmanship beneath at once.\n\n%SPEECH_ON%This one is too hard to bite.%SPEECH_OFF% With faint disgust, she pushes it into your hands. %SPEECH_ON%It's for you.%SPEECH_OFF%\n\nYou do not ask where its former owner is now.}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Store it.",
					function getResult( _event )
					{
						return 0;
					}
				}
			],
			function start( _event )
			{
				try
				{
					local name = ::Flandre.HuntResult.Detail;
					if (name != "")
					{
						this.List.push({
							id = 1,
							icon = "ui/icons/asset_money.png",
							text = "[color=#1e468f]" + name + "[/color] has been placed in the stash"
						});
					}
				}
				catch (e) {}
			}
		});

		// ---- D：野兽素材 ----
		this.m.Screens.push({
			ID = "D",
			Text = "{Several still-warm pelts and bones are stacked neatly before you. She clearly sorted them before bringing them over.\n\n%SPEECH_ON%These can be sold for money, right?%SPEECH_OFF% She looks up, waiting for praise. %SPEECH_ON%My sister says I need to learn to earn things myself.%SPEECH_OFF%\n\nYou decide not to investigate what lies beyond the grass.}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Store it.",
					function getResult( _event )
					{
						return 0;
					}
				}
			],
			function start( _event )
			{
				try
				{
					local detail = ::Flandre.HuntResult.Detail;
					if (detail != "")
					{
						this.List.push({
							id = 1,
							icon = "ui/icons/asset_money.png",
							text = "[color=#1e468f]" + detail + "[/color] has been placed in the stash"
						});
					}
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

			// 姐姐在队时两个事件各 50%；不在队时猎杀之夜独占
			if (::Remilia.hasRemiliaInRoster() && ::Math.rand(1, 100) > 50) return;

			this.m.Score = 100;
		}
		catch (e) { ::Flandre.log("hunt night score error: " + e); }
	}

	function onPrepare()
	{
	}

});
