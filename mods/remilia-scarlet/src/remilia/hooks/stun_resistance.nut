// Supernatural stun resistance shared by Remilia's Kindred and Flandre.
//
// Battle Brothers exposes full stun immunity through IsImmuneToStun, but not a generic
// "stun threshold" multiplier like ThresholdToReceiveInjuryMult. To make "stun resistance x2"
// work for vanilla stun sources, roll a 50% innate save when effects.stunned is added.

::Remilia.getSupernaturalStunResistChance <- function( _actor )
{
	if (_actor == null)
	{
		return 0;
	}

	local chance = 0;

	try
	{
		if (::Remilia.isKindred(_actor))
		{
			chance = ::Math.max(chance, ::Remilia.Config.KindredStunResistChance);
		}
	}
	catch (e) {}

	try
	{
		if (("Flandre" in ::getroottable())
			&& ("Config" in ::Flandre)
			&& ("isFlandreActor" in ::Flandre)
			&& ::Flandre.isFlandreActor(_actor))
		{
			chance = ::Math.max(chance, ::Flandre.Config.TraitStunResistChance);
		}
	}
	catch (e) {}

	return chance;
};

::Remilia.rollSupernaturalStunResistance <- function( _actor )
{
	local chance = ::Remilia.getSupernaturalStunResistChance(_actor);
	if (chance <= 0)
	{
		return false;
	}

	try
	{
		if (_actor.getCurrentProperties().IsImmuneToStun)
		{
			return false;
		}
	}
	catch (e) {}

	return ::Math.rand(1, 100) <= chance;
};

::Remilia.logSupernaturalStunResistance <- function( _actor )
{
	try
	{
		if (_actor != null && !_actor.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_actor) + "Resisted dizziness with supernatural presence");
		}
	}
	catch (e) {}
};

try
{
	::Remilia.MH.hook("scripts/skills/effects/stunned_effect", function(q) {
		q.onAdded = @(__original) function()
		{
			try
			{
				local actor = this.getContainer().getActor();
				if (::Remilia.rollSupernaturalStunResistance(actor))
				{
					::Remilia.logSupernaturalStunResistance(actor);
					this.removeSelf();
					return;
				}
			}
			catch (e) { ::Remilia.log("stun resistance roll error: " + e); }

			return __original();
		}
	});

	::Remilia.log("supernatural stun resistance hook installed");
}
catch (e)
{
	::Remilia.log("supernatural stun resistance hook failed: " + e);
}