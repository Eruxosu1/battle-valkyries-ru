// Blood Frenzy: when a Kindred reaches maximum Hunger with no higher-ranked Kindred present to
// keep it in check, it loses all control and turns on the living. This replicates the exact
// control-transfer the vanilla Hexe charm uses (store the original AI agent + faction, swap in the
// charmed_player_agent and a hostile faction, restore both on removal) - so the AI takes over and
// the frenzied Kindred attacks the nearest living thing. Lasts the whole battle (removed after).
this.remilia_frenzy_effect <- this.inherit("scripts/skills/skill", {
	m = {
		OriginalAgent = null,
		OriginalFaction = null,
		OriginalSocket = null
	},

	function create()
	{
		this.m.ID = "effects.remilia_frenzy";
		this.m.Name = "blood madness";
		this.m.Icon = "skills/status_effect_85.png";
		this.m.IconMini = "status_effect_85_mini";
		this.m.Overlay = "status_effect_85";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getName()
	{
		return this.m.Name;
	}

	function getDescription()
	{
		return "Unbearable hunger and thirst have caused this Kindred to completely lose control and attack the nearest living creature, friend or foe. Only higher-order Kindred could have suppressed it. Feed your Kindred before hunger and thirst devour them.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() }
		];
	}

	// Take control away from the player and hand the actor to the AI on a hostile faction.
	function onAdded()
	{
		local actor = this.getContainer().getActor();
		if (actor == null) return;

		try
		{
			if (actor.isPlayerControlled())
			{
				this.m.OriginalAgent = actor.getAIAgent();
				actor.setAIAgent(this.new("scripts/ai/tactical/agents/charmed_player_agent"));
				actor.getAIAgent().setActor(actor);
			}
		}
		catch (e) { ::Remilia.log("frenzy agent error: " + e); }

		try
		{
			this.m.OriginalFaction = actor.getFaction();
			actor.setFaction(this.Const.Faction.Beasts);
		}
		catch (e) { ::Remilia.log("frenzy faction error: " + e); }

		try
		{
			this.m.OriginalSocket = actor.getSprite("socket").getBrush().Name;
			actor.getSprite("socket").setBrush("bust_base_beasts");
		}
		catch (e) {}

		try { actor.setDirty(true); } catch (e) {}
		try { this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + "Caught in blood madness!"); } catch (e) {}
	}

	// Restore player control / original faction when the frenzy ends (battle over, or death).
	function onRemoved()
	{
		if (this.getContainer() == null) return;
		local actor = this.getContainer().getActor();
		if (actor == null) return;

		try { if (this.m.OriginalAgent != null) actor.setAIAgent(this.m.OriginalAgent); } catch (e) {}
		try { if (this.m.OriginalFaction != null) actor.setFaction(this.m.OriginalFaction); } catch (e) {}
		try { if (this.m.OriginalSocket != null) actor.getSprite("socket").setBrush(this.m.OriginalSocket); } catch (e) {}
		try { actor.setDirty(true); } catch (e) {}
	}

	function onDeath( _fatalityType )
	{
		this.onRemoved();
	}
});

