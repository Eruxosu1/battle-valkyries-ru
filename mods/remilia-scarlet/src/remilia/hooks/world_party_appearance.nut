// World-map party figure. On the overworld BB draws the whole party as a single figure sprite
// (normally figure_player_*); it does NOT render individual brother busts. So - exactly like the
// Battle Valkyries world_party_appearance - we swap the party's "body" sprite to a custom world
// bust brush (world_bloodfiend_lorelei_bust, legacy internal brush name) so the coven shows Lorelei on the map. Only applied
// while a skinned Kindred is actually in the roster, so non-Remilia companies are untouched.

::Remilia.WorldPartyBrush <- "world_bloodfiend_lorelei_bust";

// Default BB party figure - used to force a NORMAL look for a Kindred coven that has no custom
// bust (e.g. the Fourth Kindred), overriding another mod (the Valkyries) that forces its own bust.
::Remilia.DefaultPartyBrush <- "figure_player_01";

// Is the player's company a Remilia coven with a SKINNED Kindred (Lorelei, custom bust)?
::Remilia.partyHasSkinnedKindred <- function()
{
	try
	{
		local enabled = false;
		try { enabled = ::Remilia.Config.SkinEnabled; } catch (e) {}
		if (!enabled) return false;

		if (::World == null || ::World.getPlayerRoster() == null) return false;
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (bro.getFlags().has("remilia.skin")) return true; } catch (e2) {}
		}
	}
	catch (e) {}
	return false;
};

// Does the company contain ANY Kindred at all?
::Remilia.partyHasKindred <- function()
{
	try
	{
		if (::World == null || ::World.getPlayerRoster() == null) return false;
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ::Remilia.isKindred(bro)) return true;
		}
	}
	catch (e) {}
	return false;
};

::Remilia.applyWorldPartyBrush <- function( _party = null )
{
	local player = _party;
	if (player == null)
	{
		try { player = ::World.State.getPlayer(); } catch (e) { player = null; }
	}
	if (player == null) return false;

	// Don't fight the camping visuals.
	try { if (::World.Assets.isCamping()) return false; } catch (e) {}

	// Choose the brush for a Remilia coven: Lorelei's bust if skinned, else the default BB
	// figure (to override the Valkyrie mod's forced company bust). Leave non-Kindred parties alone.
	local brush = null;
	if (::Remilia.partyHasSkinnedKindred())
	{
		brush = ::Remilia.WorldPartyBrush;
		// 二小姐单独在队时换成她自己的世界地图头像（解析函数由 flandre/hooks/skin.nut 装上）
		try { if ("getWorldPartyBrush" in ::Flandre) brush = ::Flandre.getWorldPartyBrush(); } catch (e) {}
	}
	else if (::Remilia.partyHasKindred()) brush = ::Remilia.DefaultPartyBrush;
	if (brush == null) return false;

	try
	{
		local body = player.getSprite("body");
		local current = "";
		try { if (body.HasBrush) current = body.getBrush().Name; } catch (e) {}

		if (current != brush)
		{
			body.setBrush(brush);
		}
		return true;
	}
	catch (e) { ::Remilia.log("[WorldParty] apply error: " + e); }
	return false;
};

::Remilia.MH.hook("scripts/entity/world/player_party", function(q) {
	q.onInit = @(__original) function()
	{
		__original();
		try { ::Remilia.applyWorldPartyBrush(this); } catch (e) {}
	}

	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);
		try { ::Remilia.applyWorldPartyBrush(this); } catch (e) {}
	}

	q.onUpdate = @(__original) function()
	{
		__original();
		try { ::Remilia.applyWorldPartyBrush(this); } catch (e) {}
	}

	q.setCamping = @(__original) function( _c )
	{
		__original(_c);
		if (!_c) { try { ::Remilia.applyWorldPartyBrush(this); } catch (e) {} }
	}
});

::Remilia.MH.hook("scripts/states/world/asset_manager", function(q) {
	q.updateLook = @(__original) function( _updateTo = -1 )
	{
		__original(_updateTo);
		try { ::Remilia.applyWorldPartyBrush(null); } catch (e) {}
	}
});

