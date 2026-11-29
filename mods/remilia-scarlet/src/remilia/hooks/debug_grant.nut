// TEMPORARY dev helper: on a new campaign, give every starting company member the Remilia
// trait so lifesteal can be tested before the proper Remilia origin exists. Controlled by
// ::Remilia.Config.DebugGrantToStartingCompany. Remove once the origin is in.

::Remilia.grantTrait <- function( _actor )
{
	if (_actor == null || ::Remilia.actorHasTrait(_actor, ::Remilia.Config.TraitID))
	{
		return false;
	}

	try
	{
		_actor.getSkills().add(::new(::Remilia.Config.TraitScript));
		::Remilia.initBlood(_actor);

		// Grant all Blood Arts (temporary: normally tied to Kindred rank / origin).
		foreach( key, spec in ::Remilia.Config.Arts )
		{
			try { _actor.getSkills().add(::new(spec.Script)); }
			catch (artErr) { ::Remilia.log("grant art " + key + " error: " + artErr); }
		}

		return true;
	}
	catch (e)
	{
		::Remilia.log("grantTrait error: " + e);
		return false;
	}
};

::Remilia.MH.hook("scripts/states/world_state", function(q) {
	q.startNewCampaign = @(__original) function()
	{
		__original();

		if (!::Remilia.Config.DebugGrantToStartingCompany)
		{
			return;
		}

		try
		{
			local count = 0;

			if (::World != null && ::World.getPlayerRoster() != null)
			{
				foreach( bro in ::World.getPlayerRoster().getAll() )
				{
					if (::Remilia.grantTrait(bro))
					{
						count = ++count;
					}
				}
			}

			::Remilia.log("debug: granted Remilia trait to " + count + " starting company member(s)");
		}
		catch (e)
		{
			::Remilia.log("debug grant error: " + e);
		}
	}
});

