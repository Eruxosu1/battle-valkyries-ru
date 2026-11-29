// Shared Blood pool for the current battle. All Remilias on the field draw from and feed
// this single pool. It is battle-scoped: it starts at 0, fills from bleed damage and enemy
// deaths, is capped at Config.PoolMax, and is reset when the battle ends.
//
// Stored as a plain global (not serialized) because Battle Brothers does not allow saving
// mid-tactical-battle, so there is nothing to persist.

::Remilia.Battle <- {
	Blood = 0
};

::Remilia.getPool <- function()
{
	return ::Remilia.Battle.Blood;
};

::Remilia.getPoolMax <- function()
{
	return ::Remilia.Config.PoolMax;
};

::Remilia.setPool <- function( _value )
{
	local v = _value;
	if (v < 0) v = 0;
	if (v > ::Remilia.Config.PoolMax) v = ::Remilia.Config.PoolMax;

	::Remilia.Battle.Blood = v;

	// Push the new value to the on-screen readout (no-op until the combat UI layer exists).
	try { ::Remilia.updatePoolUI(); } catch (e) {}
};

::Remilia.addPool <- function( _delta )
{
	::Remilia.setPool(::Remilia.getPool() + _delta);
	try { ::Remilia.addLifetimeBlood(_delta); } catch (e) {}
};

// Try to spend _amount from the pool. Returns the shortfall that could NOT be paid from the
// pool (0 if fully covered) so callers can charge the remainder to a Remilia's Hitpoints.
::Remilia.spendPool <- function( _amount )
{
	local have = ::Remilia.getPool();

	if (have >= _amount)
	{
		::Remilia.setPool(have - _amount);
		return 0;
	}

	::Remilia.setPool(0);
	return _amount - have;
};

// Reset the pool for a fresh battle.
::Remilia.resetPool <- function()
{
	::Remilia.setPool(0);
	try { ::Remilia.resetPhases(); } catch (e) {}
};

// Overwritten by the combat-UI layer once it is loaded; a safe no-op by default so the pool
// logic works even without any UI.
::Remilia.updatePoolUI <- function()
{
};

