// Demon Night: ordinary demon (tactical). Base: the vanilla enemy zombie_knight, same family as the
// Battle Valkyries expanded enemies. Demons do NOT use weapons: equipment is never assigned, and their
// skills are their own (added in stage 3). HP comes from the mod config (OrdinaryHPMax, capped).
this.demon_ordinary <- this.inherit("scripts/entity/tactical/enemies/zombie_knight", {
	m = {},
	Statistics = { Kills = 0, Hits = 0, Damage = 0 },
	function create()
	{
		this.zombie_knight.create();
		this.getFlags().set("BVDemon", true);
		this.getFlags().set("BVDemonKind", "ordinary");
		this.m.Name = "Демон";
		// Demons never rise as zombies (the vanilla zombie corpse rises at the start of a round).
		try { this.m.ResurrectionChance <- 0; this.m.ResurrectionValue <- 0.0; } catch (e) {}
	}

	// Death fade (TZ 22): removal from the field waits for the dust fade, which then calls the real removal.
	function removeFromMap()
	{
		if (("DustFading" in this.m) && this.m.DustFading && !(("DustDone" in this.m) && this.m.DustDone))
		{
			return;
		}
		this.zombie_knight.removeFromMap();
	}

	// A fallen demon leaves nothing behind: no corpse, so nothing can resurrect it (canon: the body turns to dust).
	function onDeath( _killer, _skill, _tile, _fatalityType )
	{
		::BVDemonNight.Fx.dust(_tile);
		// Skip the zombie onDeath: it lays the corpse decals (bust_*_dead, spawnDetail with DetailFlag.Corpse, zombie.nut
		// lines 98-332), which is the body left on the field. Demons call the actor base directly.
		try { this.actor.onDeath(_killer, _skill, _tile, _fatalityType); } catch (e) { ::BVDemonNight.warn("actor onDeath failed: " + e); }
		try { ::BVDemonNight.DustFade.start(this); } catch (e) { ::BVDemonNight.warn("dust fade failed: " + e); }
		try
		{
			if (_tile != null && _tile.Properties.has("Corpse"))
			{
				_tile.Properties.remove("Corpse");
				::logInfo("[Demon Night][Death] demon corpse removed (no resurrection) at " + _tile.X + "," + _tile.Y);
			}
		}
		catch (e) { ::BVDemonNight.warn("corpse removal failed: " + e); }
	}

	// A missing key throws in Squirrel: the profile is read only through this guarded accessor.
	function profileOrNull()
	{
		return ("Profile" in this.m) ? this.m.Profile : null;
	}

	// Demons use only their own skills: remove the vanilla attack and active skills (and the zombie bite by name),
	// whatever their ID. Our skills keep the "bv_demon_night." prefix. Runs at creation and at each combat start,
	// because some vanilla skills are granted later (the bite was still present after the first pass).
	function stripVanillaSkills()
	{
		try
		{
			local removed = 0;
			foreach (ref in this.getSkills().query(0x7FFFFFFF, true))
			{
				local sk = ref;
				local id = sk.getID();
				if (typeof id == "string" && id.find("bv_demon_night.") == 0) continue;
				local attack = false;
				try { attack = sk.isActive() || sk.m.IsAttack || sk.getName() == "Укус восставшего"; } catch (e) {}
				if (!attack) continue;
				::logInfo("[Demon Night][Skills] remove vanilla: " + id + " (" + sk.getName() + ")");
				this.getSkills().remove(sk);
				removed++;
			}
			::logInfo("[Demon Night][Skills] vanilla skills removed: " + removed);
		}
		catch (e)
		{
			::logWarning("[Demon Night][Skills] could not remove vanilla skills: " + e);
		}
	}

	// Re-check at combat start: vanilla skills granted after creation are removed too.
	function onCombatStart()
	{
		try { this.zombie_knight.onCombatStart(); } catch (e) {}
		this.stripVanillaSkills();
	}

	function onInit()
	{
		this.zombie_knight.onInit();
		// Hit points: the planned value +-15% per demon (random), so demons differ at the start.
		local hp = (::BVDemonNight.Config.OrdinaryHPMax * ::BVDemonNight.Stats.rollRange(1.0 - ::BVDemonNight.Config.HPVariance, 1.0 + ::BVDemonNight.Config.HPVariance)).tointeger();
		local p = this.m.BaseProperties;
		local zombieHP = p.Hitpoints;   // the inherited zombie knight hit points, before the demon override
		p.Hitpoints = hp;
		this.m.Hitpoints = hp;
		// Profile (TZ 9): the spec of the demon comes from the spawner (training menu) or is rolled (wild or clan, stage I).
		local spec = null;
		local useProfile = ::BVDemonNight.Config.UseProfileSkills;
		try
		{
			spec = ::BVDemonNight.Spawn.take();
			if (spec == null) spec = useProfile ? ::BVDemonNight.Loadout.randomSpec() : { Family = "carnivore", Clan = null, Stage = "I" };
			this.m.Profile <- ::BVDemonNight.Registry.profile(spec.Family, spec.Clan, spec.Stage);
			::logInfo("[Demon Night][Profile] " + this.profileOrNull().FamilyName + (spec.Clan != null ? (" clan " + spec.Clan) : " wild") + " stage " + this.profileOrNull().Stage);
		}
		catch (e) { ::BVDemonNight.warn("profile failed: " + e); }
		// Ocular demons fight at range (TZ 2); the others are melee with the occasional long attack.
		if (useProfile && this.profileOrNull() != null && this.profileOrNull().Family == "ocular") this.getFlags().set("BVDemonRanged", true);
		// Combat stats from the company (systems/demon_stats.nut). Hit points stay on their own logic.
		try { ::BVDemonNight.Stats.apply(this, p, this.getFlags().get("BVDemonRanged") == true); } catch (e) { ::BVDemonNight.warn("stats apply failed: " + e); }
		// Clan marker (awakening applies to clan demons only). Wild demons (no clan) keep no marker.
		if (this.profileOrNull() != null && this.profileOrNull().Clan != null) this.getFlags().set("BVDemonClan", this.profileOrNull().Clan);
		this.m.CurrentProperties = clone p;
		// A demon requested at stage II or III (training battle) starts awakened / evolved, with the stage stat bonuses.
		try
		{
			if (this.profileOrNull() != null && this.profileOrNull().Stage != "I" && this.profileOrNull().Clan != null)
			{
				this.getFlags().set("BVDemonAwakened", true);
				this.getFlags().set("BVDemonAwakenRound", 0);
				::BVDemonNight.Awaken.scaleStats(this, ::BVDemonNight.Config.AwakenStatMult);
				if (this.profileOrNull().Stage == "III")
				{
					this.getFlags().set("BVDemonEvolved", true);
					::BVDemonNight.Awaken.scaleStats(this, ::BVDemonNight.Config.EvolveStatMult);
				}
			}
		}
		catch (e) { ::BVDemonNight.warn("preset stage failed: " + e); }
		try
		{
			local oldXP = this.m.XP;
			// Experience follows hit points: the zombie knight value times (demon HP / zombie knight HP).
			local ratio = zombieHP > 0 ? hp.tofloat() / zombieHP : 1.0;
			this.m.XP = ::Math.max(oldXP, ::Math.floor(oldXP * ratio * ::BVDemonNight.Config.OrdinaryXPMult));
			if (!("XPLogged" in ::BVDemonNight)) { ::BVDemonNight.XPLogged <- true; ::logInfo("[Demon Night][XP] per demon: zombie xp=" + oldXP + " zombie hp=" + zombieHP + " demon hp=" + hp + " -> xp=" + this.m.XP); }
		}
		catch (e) { ::BVDemonNight.warn("xp set failed: " + e); }
		// Career stats and other mods (Battle Valkyries shield adapter, career_stats) read a Statistics table on
		// the actor. Demons do not have one, so their attacks raised "the index 'Statistics' does not exist" mid-fight.
		if (!("Statistics" in this)) this.rawset("Statistics", { Kills = 0, Hits = 0, Damage = 0 });
		if (!("Statistics" in this.m)) this.m.rawset("Statistics", { Kills = 0, Hits = 0, Damage = 0 });
		// Movement skill (stage 3, first one implemented): every ordinary demon has Shadow Step for now.
		// Demons use only their own skills (see stripVanillaSkills).
		this.stripVanillaSkills();
		if (useProfile && this.profileOrNull() != null)
		{
			// Skills of the profile: family attacks + clan abilities at the demon's stage, the family movement pool.
			::BVDemonNight.Loadout.sync(this);
			::BVDemonNight.MovePack.grantFamily(this);
		}
		else
		{
			// Old test grants (UseProfileSkills = false).
			this.getSkills().add(this.new("scripts/skills/actives/demon_night/demon_melee_claw_skill"));
			this.getSkills().add(this.new("scripts/skills/actives/demon_night/demon_melee_gale_skill"));
			this.getSkills().add(this.new("scripts/skills/actives/demon_night/demon_melee_feed_skill"));
			if (!::BVDemonNight.MovePack.grant(this))
			{
				this.m.MoveSkills <- [];
				local ss = this.new("scripts/skills/actives/demon_night/demon_move_shadow_step");
				this.getSkills().add(ss);
				this.m.MoveSkills.push(ss);
			}
			if (::Math.rand(1, 100) <= ::BVDemonNight.Config.DemonRangedChance)
			{
				this.getSkills().add(this.new("scripts/skills/actives/demon_night/demon_far_shot_skill"));
				this.getFlags().set("BVDemonRanged", true);
				::logInfo("[Demon Night][Ranged] far shot granted to " + this.getName());
			}
		}
		try { ::BVDemonNight.Sprites.apply(this); } catch (e) { ::BVDemonNight.warn("sprite failed: " + e); }
		try { ::BVDemonNight.Auras.apply(this); } catch (e) {}
		::logInfo("[Demon Night][Demon] onInit hp config=" + hp + " set=" + this.m.Hitpoints);
		this.assignDemonAgent();
	}

	// Own AI agent (scripts/ai/tactical/agents/demon_night_agent). Same assignment order as Battle Valkyries uses in
	// valkyrie_temporary_control.nut (setActor + setAIAgent). On any error the vanilla zombie_knight agent stays.
	function assignDemonAgent()
	{
		if (!::BVDemonNight.Config.DemonCustomAgent) return;
		try
		{
			local agent = this.new("scripts/ai/tactical/agents/demon_night_agent");
			agent.setActor(this);
			if (this.getFlags().get("BVDemonRanged") == true)
			{
				agent.m.Properties.IsRangedUnit = true;
				agent.m.Properties.EngageRangeMin = 3;
				agent.m.Properties.EngageRangeMax = ::BVDemonNight.Config.DemonRangedMaxRange;
				agent.m.Properties.EngageRangeIdeal = ::BVDemonNight.Config.DemonRangedIdealRange;
				agent.m.Properties.BehaviorMult[::Const.AI.Behavior.ID.EngageMelee] = 0.25;
			}
			this.setAIAgent(agent);
			if (::BVDemonNight.Config.UseProfileSkills) { try { ::BVDemonNight.Loadout.syncAI(this); } catch (e) { ::logWarning("[Demon Night][Loadout] AI sync failed: " + e); } }
			::logInfo("[Demon Night][AI] demon agent assigned to " + this.getID() + " ranged=" + (this.getFlags().get("BVDemonRanged") == true));
		}
		catch (e)
		{
			::logInfo("[Demon Night][AI] demon agent FAILED, vanilla agent kept: " + e);
		}
	}

	// Hit chance rule: once this round's damage allowance is spent, enemies hit this demon only by luck (5%).
	// Raising the defense lowers the hit chance for every caller (tooltip and the actual roll alike), whatever
	// other mods do to the chance. Own class method: the demon's getDefense replaces the parent's for this class only.
	function getDefense(...)
	{
		// Declares no parameters (the engine rejects a descendant that adds required ones); forwards exactly three
		// arguments, which is what the Battle Valkyries wrapper of the parent expects.
		local a = vargv.len() > 0 ? vargv[0] : null;
		local b = vargv.len() > 1 ? vargv[1] : null;
		local c = vargv.len() > 2 ? vargv[2] : null;
		local d = this.zombie_knight.getDefense(a, b, c);
		try { d += ::BVDemonNight.Passive.rangedDefenseBonus(this, b); } catch (e) {}
		// Round cap reached: hit chance = 5% + max(0, attacker attack - demon's comparison value). The engine's hit
		// chance is attacker skill - returned defence, so the returned value is min(comparison, attacker skill) - 5.
		try
		{
			if (::BVDemonNight.DamageCap.exhausted(this))
			{
				// Melee: the demon's own attack (MeleeSkill) is compared with the attacker's melee attack.
				// Ranged: the demon's ranged defence (the value d) is compared with the attacker's ranged attack.
				local skillA = 0;
				local ranged = b != null && b.m.IsRanged;
				if (c != null) skillA = ranged ? c.RangedSkill : c.MeleeSkill;
				local ref = ranged ? d : this.m.CurrentProperties.MeleeSkill;
				if (skillA > 0) return this.Math.min(ref, skillA) - 5;
				return d + 1000;
			}
		}
		catch (e) {}
		return d;
	}

	// A demon drawn as a portrait bust has no injury layers of the zombie knight art.
	function onUpdateInjuryLayer()
	{
		if (("DemonSpriteSet" in this.m) && this.m.DemonSpriteSet) return;
		try { this.zombie_knight.onUpdateInjuryLayer(); } catch (e) {}
	}

	// Demons do not carry weapons. The parent would hand out a random weapon set.
	function assignRandomEquipment()
	{
	}
});
