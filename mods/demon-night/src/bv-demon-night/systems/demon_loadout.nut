// Demon Night loadout (TZ 9, 10): the skills of a demon come from its profile - family, clan and stage - not from the
// test grants. The registry lists skill IDs per stage; a script path is derived from the ID:
//   bv_demon_night.attack.<family>.<name>[_ii|_iii]  ->  demon_family_<family>_<name>[_ii|_iii]
//   bv_demon_night.clan.<NN>.<name>[_ii|_iii]        ->  demon_clan<NN>_<name>[_ii|_iii]
// (checked: all 159 registry IDs map to an existing skill file).
::BVDemonNight.Spawn <- {
	Spec = null,   // { Family, Clan, Stage } for the NEXT demon created; consumed by the demon's onInit

	function take()
	{
		local s = this.Spec;
		this.Spec = null;
		return s;
	}
};

::BVDemonNight.Loadout <- {
	Prefixes = [ "bv_demon_night.attack.", "bv_demon_night.clan." ],

	function scriptOf( _id )
	{
		// "bv_demon_night" "." kind "." a "." b  (b may be a name with an _ii/_iii suffix)
		local parts = [];
		local rest = _id;
		for (local i = 0; i < 3; i++)
		{
			local d = rest.find(".");
			if (d == null) return null;
			parts.push(rest.slice(0, d));
			rest = rest.slice(d + 1);
		}
		// parts = [ "bv_demon_night", kind, a ], rest = b
		local file = parts[1] == "attack" ? ("demon_family_" + parts[2] + "_" + rest) : ("demon_clan" + parts[2] + "_" + rest);
		return "scripts/skills/actives/demon_night/" + file;
	},

	// The spec of a demon that was not requested explicitly (campaign attacks, plain spawns).
	function randomSpec()
	{
		local c = ::BVDemonNight.Config;
		local reg = ::BVDemonNight.Registry;
		local clans = [];
		foreach (k, v in reg.Clans) clans.push(k);
		if (::Math.rand(1, 100) <= c.DemonClanChance && clans.len() > 0)
		{
			local n = clans[::Math.rand(0, clans.len() - 1)];
			return { Family = reg.Clans[n].Family, Clan = n, Stage = "I" };
		}
		local fams = [];
		foreach (k, v in reg.Families) fams.push(k);
		return { Family = fams[::Math.rand(0, fams.len() - 1)], Clan = null, Stage = "I" };
	},

	// Attack skill IDs of a profile at its stage. Stage II/III fall back to the nearest written version.
	function idsFor( _profile )
	{
		local reg = ::BVDemonNight.Registry;
		local f = reg.Families[_profile.Family];
		local st = _profile.Stage;
		local ids = [];
		local fam = f.AttackIds;
		if (st == "II" && "AttackIdsII" in f) fam = f.AttackIdsII;
		if (st == "III") fam = ("AttackIdsIII" in f) ? f.AttackIdsIII : (("AttackIdsII" in f) ? f.AttackIdsII : f.AttackIds);
		ids.extend(fam);
		if (_profile.Clan != null)
		{
			local c = reg.Clans[_profile.Clan];
			local cl = c.AbilityIds;
			if (st == "II" && "AbilityIdsII" in c) cl = c.AbilityIdsII;
			if (st == "III")
			{
				if ("AbilityIdsIII" in c) cl = c.AbilityIdsIII;
				else
				{
					// Clans 01, 07, 09 have no stage III versions yet: stage II ones are used.
					cl = ("AbilityIdsII" in c) ? c.AbilityIdsII : c.AbilityIds;
					::logInfo("[Demon Night][Loadout] clan " + _profile.Clan + " has no stage III abilities yet; stage II used");
				}
			}
			ids.extend(cl);
		}
		return ids;
	},

	function isOurs( _id )
	{
		if (typeof _id != "string") return false;
		foreach (p in this.Prefixes) if (_id.find(p) == 0) return true;
		return false;
	},

	// Gives the demon the skills of its profile and stage, replacing family/clan skills it had (awakening, evolution).
	function sync( _actor )
	{
		local p = _actor.m.Profile;
		if (p == null) return;
		local sk = _actor.getSkills();
		local old = [];
		foreach (s in sk.query(0x7FFFFFFF, true))
		{
			if (this.isOurs(s.getID())) old.push(s);
		}
		foreach (s in old) sk.remove(s);
		local added = [];
		foreach (id in this.idsFor(p))
		{
			local path = this.scriptOf(id);
			try
			{
				sk.add(::new(path));
				added.push(id);
			}
			catch (e) { ::logWarning("[Demon Night][Loadout] could not add " + id + " (" + path + "): " + e); }
		}
		// Awakened demons (stage II and up) can absorb the fallen.
		if (p.Stage != "I" && sk.getSkillByID("bv_demon_night.absorb.corpse") == null)
		{
			try { sk.add(::new("scripts/skills/actives/demon_night/demon_absorb_skill")); } catch (e) { ::logWarning("[Demon Night][Loadout] absorb skill failed: " + e); }
		}
		::logInfo("[Demon Night][Loadout] " + _actor.getName() + " family=" + p.Family + " clan=" + p.Clan + " stage=" + p.Stage + " skills=" + added.len());
		this.syncAI(_actor);
	},

	// The AI behaviours only use skills listed in their PossibleSkills: melee (reach up to 2) in the default attack,
	// longer reach in the demon ranged attack and in the ranged engagement.
	function syncAI( _actor )
	{
		local agent = null;
		try { agent = _actor.getAIAgent(); } catch (e) { agent = null; }
		if (agent == null) return;
		local melee = [];
		local ranged = [];
		foreach (s in _actor.getSkills().query(0x7FFFFFFF, true))
		{
			local id = s.getID();
			if (!this.isOurs(id)) continue;
			if (s.m.MaxRange >= 3) ranged.push(id); else melee.push(id);
		}
		local B = ::Const.AI.Behavior.ID;
		local touched = 0;
		foreach (b in agent.m.Behaviors)
		{
			local list = null;
			if (b.m.ID == B.AttackDefault) list = melee;
			else if (b.m.ID == B.AttackBow) list = ranged;
			else if (("EngageRanged" in B) && b.m.ID == B.EngageRanged) list = ranged;
			if (list == null) continue;
			// A fresh array per demon: the default array of a behaviour may be shared between instances.
			local fresh = [];
			foreach (x in b.m.PossibleSkills) if (!this.isOurs(x)) fresh.push(x);
			fresh.extend(list);
			b.m.PossibleSkills = fresh;
			touched++;
		}
		::logInfo("[Demon Night][Loadout] AI lists: melee=" + melee.len() + " ranged=" + ranged.len() + " behaviours=" + touched);
	},

	// Awakening / evolution: new stage, new skills, new sprite.
	function restage( _actor )
	{
		try { this.sync(_actor); } catch (e) { ::logWarning("[Demon Night][Loadout] restage failed: " + e); }
		try { ::BVDemonNight.Sprites.apply(_actor); } catch (e) {}
	}
};
