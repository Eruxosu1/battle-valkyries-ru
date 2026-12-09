// Movement test pack (Demon Night, stage 3). With TestMovePack on, every demon placed gets ONE unique
// movement skill from the 15-skill list, in order, so a single battle tests all of them. The skill list is kept
// in the demon's m.MoveSkills for the movement AI (scripts/ai/tactical/behaviors/ai_demon_night_move.nut).
::BVDemonNight.MovePack <- {
	Next = 0,
	Ids = [ "shadow_step", "vanish_strike", "mist_glide", "moon_leap", "wind_echo", "pull_thread", "frost_stride", "double_step", "slime_sink", "rift", "behind_shadow", "night_crossing", "kraken_rush", "shade_swap", "ghost_ring" ],

	function classOf( _id )
	{
		return "scripts/skills/actives/demon_night/demon_move_" + _id;
	},

	// Movement pool of the demon's family (registry Families[..].Move): all of the family's movement skills.
	function grantFamily( _actor )
	{
		_actor.m.rawset("MoveSkills", []);
		local f = ::BVDemonNight.Registry.Families[_actor.m.Profile.Family];
		foreach (id in f.Move)
		{
			local short = id.slice(id.find("move.") + 5);
			try
			{
				local s = ::new(this.classOf(short));
				_actor.getSkills().add(s);
				_actor.m.MoveSkills.push(s);
			}
			catch (e) { ::logWarning("[Demon Night][MovePack] family move " + id + " failed: " + e); }
		}
		::logInfo("[Demon Night][MovePack] " + _actor.getName() + " family " + _actor.m.Profile.Family + " moves=" + _actor.m.MoveSkills.len());
	},

	function grant( _actor )
	{
		if (!::BVDemonNight.Config.TestMovePack) return false;
		// Two skills per demon (the design rule is 2-4 per demon): with 8 demons the 15 skills are all covered.
		_actor.m.rawset("MoveSkills", []);
		local old = _actor.getSkills().getSkillByID("bv_demon_night.move.shadow_step");
		if (old != null) _actor.getSkills().remove(old);
		for (local k = 0; k < 2; k++)
		{
			local id = this.Ids[this.Next % this.Ids.len()];
			this.Next++;
			local s = ::new(this.classOf(id));
			_actor.getSkills().add(s);
			_actor.m.MoveSkills.push(s);
			::logInfo("[Demon Night][MovePack] " + _actor.getName() + " gets " + s.getName());
		}
		return true;
	}
};
