// Turning a character into a Remilia: grants the trait, the Kindred rank, the starting
// blood, and (for now) all Blood Arts. Used by the origin and the debug grant; later the
// Kindred-siring interaction will use it too. Once the perk tree exists, only the baseline
// arts (Bloodfeast, Quench Thirst) will be granted here and the rest come from perks.

::Remilia.BaselineArts <- ["VampireSting", "BloodMark"];

// Add a Blood Art active if the actor is missing it.
::Remilia.addArtIfMissing <- function( _actor, _key )
{
	try
	{
		if (!_actor.getSkills().hasSkill("actives.remilia_" + _key))
		{
			_actor.getSkills().add(::new(::Remilia.Config.Arts[_key].Script));
		}
	}
	catch (e) { ::Remilia.log("addArtIfMissing " + _key + " error: " + e); }
};

// Re-grant a Kindred's NON-SERIALIZED active skills (Blood Arts, Embrace, Blood Bag). These are
// IsSerialized=false, so they vanish when a save is loaded - this puts them back without touching
// any serialized state (rank / blood / hunger / traits all persist). Called on world load.
::Remilia.reapplyKindredSkills <- function( _actor )
{
	if (_actor == null || !::Remilia.isKindred(_actor)) return;

	try
	{
		local skills = _actor.getSkills();

		// The Remilia trait must already be present (isKindred gated on it). The former
		// 超凡存在/family trait is retired - its buffs now live in the Remilia trait itself.
		::Remilia.refreshPhaseSkills(_actor);

		// 七重奏常驻信息面板（仅蕾米莉亚本人，IsSerialized=false 所以读档要补回来）
		try { ::Remilia.refreshSeptetInfo(_actor); } catch (e) {}

		// Embrace + Blood Bag.
		if (!skills.hasSkill("actives.remilia_embrace"))
		{
			try { skills.add(::new(::Remilia.Config.EmbraceScript)); } catch (e) {}
		}
		if (!skills.hasSkill("actives.remilia_blood_bag"))
		{
			try { skills.add(::new(::Remilia.Config.BloodBagScript)); } catch (e) {}
		}

		// Perk-gated arts: re-add each art whose unlock perk the Kindred owns.
		if (("Legends" in ::getroottable()) && ("Perk" in ::Legends))
		{
			foreach( p in ::Remilia.ArtPerks )
			{
				try
				{
					if ((p.Const in ::Legends.Perk) && skills.hasPerk(::Legends.Perk[p.Const]))
					{
						::Remilia.addArtIfMissing(_actor, p.ArtKey);
					}
				}
				catch (e) {}
			}
		}
	}
	catch (e) { ::Remilia.log("reapplyKindredSkills error: " + e); }
};

::Remilia.makeRemilia <- function( _actor, _rank )
{
	if (_actor == null)
	{
		return false;
	}

	try
	{
		if (!::Remilia.actorHasTrait(_actor, ::Remilia.Config.TraitID))
		{
			_actor.getSkills().add(::new(::Remilia.Config.TraitScript));
		}

		// Responsibility for the descendants they will make (dormant until a childe suffers).
		::Remilia.initBlood(_actor);
		::Remilia.setKindredRank(_actor, _rank);
		::Remilia.initHunger(_actor);

		::Remilia.refreshPhaseSkills(_actor);

		// 七重奏常驻信息面板（仅蕾米莉亚本人）
		try { ::Remilia.refreshSeptetInfo(_actor); } catch (septetErr) {}

		// Every Kindred can sire lesser Kindred (Embrace), up to Config.KindredMaxSired.
		if (!_actor.getSkills().hasSkill("actives.remilia_embrace"))
		{
			try { _actor.getSkills().add(::new(::Remilia.Config.EmbraceScript)); }
			catch (embraceErr) { ::Remilia.log("makeRemilia embrace error: " + embraceErr); }
		}

		// Every Kindred can raise a Blood Bag from a nearby corpse.
		if (!_actor.getSkills().hasSkill("actives.remilia_blood_bag"))
		{
			try { _actor.getSkills().add(::new(::Remilia.Config.BloodBagScript)); }
			catch (bagErr) { ::Remilia.log("makeRemilia blood bag error: " + bagErr); }
		}

		return true;
	}
	catch (e)
	{
		::Remilia.log("makeRemilia error: " + e);
		return false;
	}
};

