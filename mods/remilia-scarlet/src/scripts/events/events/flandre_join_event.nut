this.flandre_join_event <- this.inherit("scripts/events/event", {
	m = {
		Dude = null
	},

	function create()
	{
		this.m.ID = "event.flandre_join";
		this.m.Title = "A Visitor from the Basement";
		this.m.Cooldown = 0.0;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/flandre_join.png[/img]{At the deepest hour of night, the campfire suddenly spits a shower of sparks, then sinks low as if someone has pressed it down. You look up and see a small blond figure standing beyond the reach of the firelight.\n\nThe things behind her are not wings, but slender metal branches hung with seven prism crystals of different colors. They sway gently with her breathing, scattering the firelight across the ground. %SPEECH_ON%My sister always says things outside break when you touch them, so she made me stay downstairs.%SPEECH_OFF% She tilts her head, speaking with a lightness that does not suit the words. %SPEECH_ON%But I've been down there for four hundred and ninety-five years.\n\nI don't want to count cracks in the ceiling anymore. I want to see what \"breaks at a touch\" really looks like.%SPEECH_OFF%\n\nShe extends a hand, palm up, half invitation and half display. %SPEECH_ON%Take me to war. I'll be good, as long as you keep taking me.%SPEECH_OFF%}",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Catch the figure as she pounces.",
					function getResult( _event )
					{
						// 先落 flag，保证无论后面发生什么，这个事件都不会再弹第二次。
						this.World.Flags.set(::Flandre.Config.JoinEventDoneFlag, true);

						// 防御性写法：2026-07-27 踩过一次——onHired() 在残缺角色上抛异常时，
						// 前面的 getPlayerRoster().add() 已经成功了，于是玩家每点一次选项
						// 就往队伍里塞一个隐形残缺成员（实测点到 9/36）。
						// 现在把整段包起来，异常时把刚加进去的人移除，避免污染存档。
						local dude = _event.m.Dude;
						_event.m.Dude = null;

						try
						{
							this.World.getPlayerRoster().add(dude);
							this.World.getTemporaryRoster().clear();
							dude.onHired();
						}
						catch (e)
						{
							::Flandre.log("join getResult error: " + e);
							try { this.World.getPlayerRoster().remove(dude); } catch (e2) {}
							try { this.World.getTemporaryRoster().clear(); } catch (e3) {}
						}

						return 0;
					}
				},
				{
					Text = "Send her back to the basement.",
					function getResult( _event )
					{
						this.World.Flags.set(::Flandre.Config.JoinEventDoneFlag, true);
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
				::Flandre.prepareJoinFlandre(_event.m.Dude);
				this.Characters.push(_event.m.Dude.getImagePath());
			}
		});
	}

	function onUpdateScore()
	{
		try
		{
			if (this.World.Flags.get(::Flandre.Config.JoinEventDoneFlag))
			{
				return;
			}

			if (::Flandre.hasFlandreInRoster())
			{
				this.World.Flags.set(::Flandre.Config.JoinEventDoneFlag, true);
				return;
			}

			if (this.World.getPlayerRoster().getSize() >= this.World.Assets.getBrothersMax())
			{
				return;
			}

			// 测试配置：高优先级，方便新档快速验证。正式版要调回正常概率。
			this.m.Score = ::Flandre.Config.JoinEventScore;
		}
		catch (e) { ::Flandre.log("join event score error: " + e); }
	}

	function onPrepare()
	{
	}

});
