// Generic Blood Art perk. When taken, it grants its Blood Art active skill; when removed, it
// ungrants it. Concrete perks are thin subclasses that set m.ArtKey + m.PerkConst then call
// this create(). Registered with Legends via remilia/perks.nut.
this.remilia_art_perk <- this.inherit("scripts/skills/skill", {
	m = {
		ArtKey = "",
		PerkConst = ""
	},

	function create()
	{
		::Legends.Perks.onCreate(this, ::Legends.Perk[this.m.PerkConst]);
	}

	function onAdded()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null)
			{
				return;
			}

			local id = "actives.remilia_" + this.m.ArtKey;
			if (!actor.getSkills().hasSkill(id))
			{
				actor.getSkills().add(::new(::Remilia.Config.Arts[this.m.ArtKey].Script));
			}
		}
		catch (e)
		{
			::Remilia.log("art perk onAdded " + this.m.ArtKey + ": " + e);
		}
	}

	function onRemoved()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor != null)
			{
				actor.getSkills().removeByID("actives.remilia_" + this.m.ArtKey);
			}
		}
		catch (e)
		{
		}
	}
});

