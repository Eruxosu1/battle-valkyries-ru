// Demon Night: the demons' own AI agent (stage 3). Built the way Legends builds its agents
// (legend_vala_warden_agent, legend_demonalp_agent): inherit scripts/ai/tactical/agent, set the Properties,
// add the behaviours in onAddBehaviors. The vanilla ai_attack_bow list of weapon skills is not used; the ranged
// attack is demon_night_ai_ranged_attack (same logic as the vanilla behaviour, but it looks for demon skills).
// Melee skills of the demon attack pool go into ai_attack_default.m.PossibleSkills (as legend_demonalp_agent does).
this.demon_night_agent <- this.inherit("scripts/ai/tactical/agent", {
	m = {},
	function create()
	{
		this.agent.create();
		// The engine scales every behaviour by Properties.BehaviorMult[ID]. Our movement behaviour has a new ID that
		// the table does not know, so it was never evaluated (no [Move] eval lines). Give it a neutral multiplier.
		local id = this.Const.AI.Behavior.ID.DemonNightMove;
		try
		{
			// BehaviorMult is an array indexed by behaviour ID (Legends assigns BehaviorMult[ID] directly). It has no rawset.
			local bm = this.m.Properties.BehaviorMult;
			while (bm.len() <= id) bm.push(1.0);
			bm[id] = 1.0;
			::logInfo("[Demon Night][AI] BehaviorMult[" + id + "] set for the movement behaviour");
		}
		catch (e)
		{
			::logWarning("[Demon Night][AI] could not set BehaviorMult for the movement behaviour: " + e);
		}
		this.m.ID = ::Const.AI.Agent.ID.DemonNight;
		this.m.Properties.TargetPriorityHitchanceMult = 0.5;
		this.m.Properties.TargetPriorityHitpointsMult = 0.3;
		this.m.Properties.TargetPriorityRandomMult = 0.0;
		this.m.Properties.TargetPriorityDamageMult = 0.2;
		this.m.Properties.TargetPriorityFleeingMult = 0.6;
		this.m.Properties.TargetPriorityHittingAlliesMult = 0.1;
		this.m.Properties.TargetPriorityFinishOpponentMult = 3.0;
		this.m.Properties.TargetPriorityCounterSkillsMult = 0.5;
		this.m.Properties.TargetPriorityArmorMult = 1.0;
		this.m.Properties.TargetPriorityMoraleMult = 0.0;
		this.m.Properties.TargetPriorityBraveryMult = 0.0;
		this.m.Properties.TargetPriorityAoEMult = 1.0;
		this.m.Properties.OverallDefensivenessMult = 0.5;
		this.m.Properties.OverallFormationMult = 0.5;
		this.m.Properties.OverallHideMult = 0.0;
		this.m.Properties.EngageRangeMin = 1;
		this.m.Properties.EngageRangeMax = 1;
		this.m.Properties.EngageRangeIdeal = 1;
		this.m.Properties.PreferWait = false;
		this.m.Properties.PreferCarefulEngage = false;
		this.m.Properties.IsRangedUnit = false;
		this.m.Properties.BehaviorMult[this.Const.AI.Behavior.ID.AttackBow] = 1.0;
		this.m.Properties.BehaviorMult[this.Const.AI.Behavior.ID.AttackDefault] = 1.0;
	}

	// Behaviour names below are all taken from the Legends agents (legend_demonalp_agent, legend_minstrel_agent).
	// Demons never flee or retreat, so ai_flee / ai_retreat are not added.
	function onAddBehaviors()
	{
		this.addBehavior(this.new("scripts/ai/tactical/behaviors/ai_break_free"));
		this.addBehavior(this.new("scripts/ai/tactical/behaviors/ai_engage_melee"));
		this.addBehavior(this.new("scripts/ai/tactical/behaviors/ai_attack_default"));

		// Ranged engagement (moves the demon to a firing position) uses our skill list instead of the vanilla one.
		local engage = this.new("scripts/ai/tactical/behaviors/ai_engage_ranged");
		engage.m.PossibleSkills.clear();
		if (!::BVDemonNight.Config.UseProfileSkills) engage.m.PossibleSkills.push("bv_demon_night.active.far_shot");
		this.addBehavior(engage);

		// The ranged attack itself.
		this.addBehavior(this.new("scripts/ai/tactical/behaviors/ai_demon_night_move"));
		// Demon melee skills (stage 3, pack 1): the vanilla default attack behaviour uses only the skills listed in
		// PossibleSkills, so the demon's own melee skills are added there.
		try
		{
			foreach (b in this.m.Behaviors)
			{
				if (b.m.ID == this.Const.AI.Behavior.ID.AttackDefault && !::BVDemonNight.Config.UseProfileSkills)
				{
					b.m.PossibleSkills.extend([ "bv_demon_night.attack.claw", "bv_demon_night.attack.gale", "bv_demon_night.attack.feed" ]);
				}
			}
		}
		catch (e)
		{
			::logWarning("[Demon Night][AI] could not add demon melee skills to attack default: " + e);
		}
		::logInfo("[Demon Night][AI] move behaviour added to demon agent");
		this.addBehavior(this.new("scripts/ai/tactical/behaviors/demon_night_ai_ranged_attack"));
	}

	function onUpdate()
	{
	}
});
