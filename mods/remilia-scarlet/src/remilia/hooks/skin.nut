// Custom bust skin for the First Kindred (Lorelei). Faithful port of the WORKING Battle Valkyries
// skin system (battle-valkyries/hooks/skin_appearance.nut): the render is done by SPRITE
// manipulation - hide the normal body-part sprites and show the bust on the "accessory" sprite,
// then setDirty(true) - NOT by pure appearance-data editing (which never rendered for us before).
// Two entry points, exactly like the Valkyries:
//   * actor.onAppearanceChanged  -> applySkinToActor (battlefield / world sprite)
//   * item_container.updateAppearance -> edit the appearance DATA + applySkinToActor (bag paperdoll)
// Capped diagnostic logging (::Remilia.SkinLog) is left ON so log.html shows whether the hook
// fires, whether the brush resolves, and whether the accessory sprite exists - so any remaining
// failure is diagnosable instead of blind.

::Remilia.SkinBrush <- {
	lorelei = "bust_bloodfiend_lorelei_skin"
};

// Sprites to hide so only the bust shows (mirrors the Valkyrie list).
::Remilia.SkinHiddenSprites <- [
	"head", "body", "hair", "beard", "beard_top", "helmet", "helmet_damage",
	"armor", "armor_upgrade_back", "armor_upgrade_front", "quiver", "surcoat",
	"injury", "injury_body", "tattoo_body", "tattoo_head",
	"permanent_injury_1", "permanent_injury_2", "permanent_injury_3", "permanent_injury_4"
];

// Capped logging. Keep it silent in the release build; raise it again if the skin needs diagnosis.
::Remilia.SkinLogCap <- 0;
::Remilia.SkinLogCount <- 0;
::Remilia.skinLog <- function( _msg )
{
	if (::Remilia.SkinLogCount >= ::Remilia.SkinLogCap)
	{
		return;
	}
	::Remilia.SkinLogCount++;
	::Remilia.log("[Skin] " + _msg);
};

::Remilia.applyCataclysmEyesToActor <- function( _actor )
{
	if (_actor == null)
	{
		return;
	}

	// Gold eyes are now painted into short-name full-bust brushes. Hide the old runtime
	// overlay sprite if a save/battle still has it, but never request an extra eye brush.
	try
	{
		local spriteName = ::Remilia.Config.CataclysmEyesSprite;
		if (_actor.hasSprite(spriteName))
		{
			local eyes = _actor.getSprite(spriteName);
			eyes.Visible = false;
			try { eyes.setBrush(""); } catch (e2) {}
		}
	}
	catch (e) {}
};

::Remilia.isSkinCustomBrushName <- function( _brushName )
{
	if (_brushName == null) return false;
	try
	{
		return _brushName.find("bust_bloodfiend_lorelei") == 0
			|| _brushName.find("bust_remilia_") == 0
			|| _brushName.find("bust_rem_eye") == 0
			// 芙兰朵露的立绘也走这套皮肤系统（brush 在 flandre/load.nut 注册进 SkinBrush）。
			// 必须在这里认领，否则 hitbox 逻辑会把她的自定义立绘误判成原版 brush。
			|| _brushName.find("bust_flandre_") == 0;
	}
	catch (e) {}
	return false;
};

// The bust brush this actor should show, or null if it has no skin / skins are disabled.
::Remilia.getSkinBrushFor <- function( _actor )
{
	if (_actor == null)
	{
		return null;
	}

	local enabled = false;
	try { enabled = ::Remilia.Config.SkinEnabled; } catch (e) {}
	if (!enabled)
	{
		return null;
	}

	local skinID = null;
	try
	{
		local f = _actor.getFlags();
		if (f.has("remilia.skin")) { skinID = f.get("remilia.skin"); }
	}
	catch (e) { return null; }

	if (skinID == null || skinID == "" || !(skinID in ::Remilia.SkinBrush))
	{
		return null;
	}

	local brushName = ::Remilia.SkinBrush[skinID];

	// Phase-based bust swap for Remilia herself. 七重奏 (Septet) uses short-name gold full-bust
	// brushes so battlefield, wait queue, and paperdoll all read the same Accessory brush.
	//
	// NOTE: the strings below are brush RESOURCE names, not .brush FILE names. They differ:
	//   phase 1 gold -> "bust_bloodfiend_lorelei_gold" (file: entity_remilia_g1.brush)
	//   phase 2 gold -> "bust_remilia_g2_skin"         (file: entity_remilia_g2.brush)
	//   phase 3 gold -> "bust_remilia_g3_skin"         (file: entity_remilia_g3.brush)
	// The older entity_remilia_septet1/2/3 and rem_eye1/2/3 brushes are NO LONGER USED.
	local alive = true;
	try { alive = _actor.isAlive(); } catch (e) { alive = true; }

	if (alive)
	{
		try
		{
			if (::Remilia.isRemiliaActor(_actor))
			{
				local ph = ::Remilia.getPhase();
				local septet = false;
				try { septet = ::Remilia.hasCataclysm(_actor); } catch (eS) { septet = false; }

				if (septet)
				{
					if (ph >= ::Remilia.Phase.Red) { brushName = "bust_remilia_g3_skin"; }
					else if (ph >= ::Remilia.Phase.New) { brushName = "bust_remilia_g2_skin"; }
					else { brushName = "bust_bloodfiend_lorelei_gold"; }
				}
				else if (ph >= ::Remilia.Phase.Red) { brushName = "bust_remilia_p3_skin"; }
				else if (ph >= ::Remilia.Phase.New) { brushName = "bust_remilia_p2_skin"; }
			}
		}
		catch (e) {}
		return brushName;
	}

	// Flandre's gold-eye form is a transient reaction state. If she dies while it is active,
	// use the stable phase-two corpse brush instead of requesting a separate gold-eye corpse.
	// This covers the exact path where a low-HP Flandre triggers reaction and then dies.
	try
	{
		if (("Flandre" in ::getroottable())
			&& ("isFlandreActor" in ::Flandre)
			&& ::Flandre.isFlandreActor(_actor)
			&& skinID == "flandre_g2"
			&& ("flandre_p2" in ::Remilia.SkinBrush))
		{
			return ::Remilia.SkinBrush["flandre_p2"] + "_dead";
		}
	}
	catch (e) {}

	// All other phase/gold variants reuse their prepared dead bust.
	return ::Remilia.SkinBrush[skinID] + "_dead";
};

// Battlefield / world sprite render: hide body-part sprites, show the bust on "accessory".
::Remilia.applySkinToActor <- function( _actor, _setDirty = true )
{
	local brush = ::Remilia.getSkinBrushFor(_actor);
	if (brush == null)
	{
		return;
	}

	local name = "?";
	local alive = "?";
	local player = "?";
	local hasAccessory = false;
	local hasHitbox = false;
	try { name = _actor.getName(); } catch (e) {}
	try { alive = "" + _actor.isAlive(); } catch (e) {}
	try { player = "" + _actor.isPlayerControlled(); } catch (e) {}

	try
	{
		local bodyHitboxBrush = null;
		local headHitboxBrush = null;
		try
		{
			if (_actor.hasSprite("body"))
			{
				local bodySprite = _actor.getSprite("body");
				if (bodySprite.HasBrush)
				{
					local bodyBrush = bodySprite.getBrush().Name;
					if (!::Remilia.isSkinCustomBrushName(bodyBrush)) bodyHitboxBrush = bodyBrush;
				}
			}
		}
		catch (eB) {}
		try
		{
			if (_actor.hasSprite("head"))
			{
				local headSprite = _actor.getSprite("head");
				if (headSprite.HasBrush)
				{
					local headBrush = headSprite.getBrush().Name;
					if (!::Remilia.isSkinCustomBrushName(headBrush)) headHitboxBrush = headBrush;
				}
			}
		}
		catch (eH0) {}

		foreach( spriteName in ::Remilia.SkinHiddenSprites )
		{
			if (_actor.hasSprite(spriteName))
			{
				_actor.getSprite(spriteName).Visible = false;
			}
		}

		if (_actor.hasSprite("accessory"))
		{
			hasAccessory = true;
			local accessory = _actor.getSprite("accessory");
			accessory.setBrush(brush);
			accessory.Visible = true;
			try { accessory.Alpha = 255; } catch (eA) {}
		}

		// BB tactical hover/selection is tied to the normal body/head sprites more reliably than
		// to Accessory. Keep the body as a near-invisible hitbox, but leave the head hidden by
		// default so appearance mods cannot restore a normal human face over the bust.
		// Never write Remilia custom bust brushes here: human injury refresh would request *_injured.
		local hitboxAlpha = 1;
		local headHitboxAlpha = 0;
		try { hitboxAlpha = ::Remilia.Config.SkinHitboxAlpha; } catch (eH) {}
		try { headHitboxAlpha = ::Remilia.Config.SkinHeadHitboxAlpha; } catch (eHH) {}
		if (hitboxAlpha > 0 && bodyHitboxBrush != null && _actor.hasSprite("body"))
		{
			local bodyHitbox = _actor.getSprite("body");
			bodyHitbox.setBrush(bodyHitboxBrush);
			bodyHitbox.Visible = true;
			bodyHitbox.Alpha = hitboxAlpha;
			hasHitbox = true;
		}
		if (headHitboxAlpha > 0 && headHitboxBrush != null && _actor.hasSprite("head"))
		{
			local headHitbox = _actor.getSprite("head");
			headHitbox.setBrush(headHitboxBrush);
			headHitbox.Visible = true;
			headHitbox.Alpha = headHitboxAlpha;
			hasHitbox = true;
		}

		::Remilia.applyCataclysmEyesToActor(_actor);

		// Hide the held weapon/shield so they don't float over the bust (like Valkyrie HideWeapons).
		local hideWeapons = true;
		try { hideWeapons = ::Remilia.Config.SkinHideWeapons; } catch (e) {}
		if (hideWeapons)
		{
			foreach( wsp in ["arms_icon", "shield_icon"] )
			{
				if (_actor.hasSprite(wsp))
				{
					local s = _actor.getSprite(wsp);
					s.Visible = false;
					try { s.setBrush(""); } catch (e2) {}
				}
			}
		}

		if (_setDirty)
		{
			_actor.setDirty(true);
		}
	}
	catch (e)
	{
		::Remilia.skinLog("applySkinToActor ERROR name=" + name + " : " + e);
		return;
	}

	::Remilia.skinLog("applySkinToActor name=" + name + " alive=" + alive + " player=" + player + " brush=" + brush + " hasAccessory=" + hasAccessory + " hasHitbox=" + hasHitbox + " setDirty=" + _setDirty);
};

// Edit an actor's item-container appearance DATA (the source of truth a setDirty rebuild reads
// from). Needed on the world map: applySkinToActor pokes the live sprites, but setDirty then
// rebuilds from this data, so without editing it the skin reverts. Mirrors the Valkyries'
// reapplyAllRosterSkins (applySkinToItemContainerAppearance + applySkinToActor).
::Remilia.applySkinActorData <- function( _actor, _brush )
{
	try
	{
		local items = _actor.getItems();
		if (items != null && ("m" in items) && ("Appearance" in items.m) && items.m.Appearance != null)
		{
			::Remilia.applySkinToAppearance(items.m.Appearance, _brush);
		}
	}
	catch (e) { ::Remilia.skinLog("applySkinActorData ERROR: " + e); }
};

::Remilia.refreshSkinForActor <- function( _actor, _setDirty = true )
{
	local brush = ::Remilia.getSkinBrushFor(_actor);
	if (brush == null)
	{
		return false;
	}

	try { ::Remilia.applySkinActorData(_actor, brush); } catch (e) {}
	try { ::Remilia.applySkinToActor(_actor, _setDirty); } catch (e2) {}
	return true;
};

// Bag / inventory paperdoll: edit the appearance DATA so the rebuild hides the body parts and
// shows the bust on the Accessory.
::Remilia.applySkinToAppearance <- function( _app, _brush )
{
	try
	{
		_app.HideHead = true;
		_app.HideCorpseHead = true;
		_app.HideBody = true;
		_app.HideHair = true;
		_app.HideBeard = true;
		_app.ShowQuiver = false;
		_app.Body = "";
		_app.Armor = "";
		_app.ArmorUpgradeBack = "";
		_app.ArmorUpgradeFront = "";
		_app.Helmet = "";
		_app.HelmetDamage = "";
		_app.Quiver = "";
		_app.Accessory = _brush;

		local hideWeapons = true;
		try { hideWeapons = ::Remilia.Config.SkinHideWeapons; } catch (e) {}
		if (hideWeapons)
		{
			_app.Weapon = "";
			_app.Shield = "";
			_app.TwoHanded = false;
		}
	}
	catch (e) { ::Remilia.skinLog("applySkinToAppearance ERROR: " + e); }
};

// --- Hooks ---

// Diagnostic: report a FLAGGED actor's skin state (skip the crowd of unflagged town NPCs).
::Remilia.skinDiag <- function( _where, _actor )
{
	local hasF = false;
	try { hasF = _actor.getFlags().has("remilia.skin"); } catch (e) { return; }
	if (!hasF) return;

	local name = "?"; local val = "?";
	try { name = _actor.getName(); } catch (e) {}
	try { val = "" + _actor.getFlags().get("remilia.skin"); } catch (e) {}
	::Remilia.skinLog(_where + " name=" + name + " flagVal=" + val);
};

// Battlefield / world: after the base rebuilds the appearance, poke the sprites.
::Remilia.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onAppearanceChanged = @(__original) function( _appearance, _setDirty = true )
	{
		__original(_appearance, _setDirty);

		try
		{
			// Log EVERY fire (capped) so we can confirm the hook fires for Lorelei and see her flag.
			::Remilia.skinDiag("onAppearanceChanged", this);
			if (::Remilia.getSkinBrushFor(this) != null)
			{
				::Remilia.applySkinToActor(this, _setDirty);
			}
		}
		catch (e) {}
	}

	// Proactive: apply when combat starts (the appearance may not re-fire on its own).
	q.onInit = @(__original) function()
	{
		__original();
		try
		{
			::Remilia.skinDiag("actor.onInit", this);
			local brush = ::Remilia.getSkinBrushFor(this);
			if (brush != null)
			{
				::Remilia.applySkinActorData(this, brush);
				::Remilia.applySkinToActor(this, true);
			}
		}
		catch (e) {}
	}
});

// Proactive on the world map: whenever the world screen shows, reapply to any flagged roster bro.
::Remilia.MH.hook("scripts/states/world_state", function(q) {
	q.onShow = @(__original) function()
	{
		__original();
		try
		{
			local n = 0; local flagged = 0;
			if (::World != null && ::World.getPlayerRoster() != null)
			{
				foreach( bro in ::World.getPlayerRoster().getAll() )
				{
					if (bro == null) continue;
					n++;
					::Remilia.skinDiag("world.onShow.roster", bro);
					local brush = ::Remilia.getSkinBrushFor(bro);
					if (brush != null)
					{
						flagged++;
						::Remilia.applySkinActorData(bro, brush);
						::Remilia.applySkinToActor(bro, true);
					}
				}
			}
			::Remilia.skinLog("world.onShow fired roster=" + n + " flagged=" + flagged);
		}
		catch (e) { ::Remilia.skinLog("world.onShow ERROR: " + e); }
	}
});

// Bag paperdoll: edit the appearance data, then poke the actor's sprites too.
::Remilia.InContainerUpdate <- false;
::Remilia.MH.hook("scripts/items/item_container", function(q) {
	q.updateAppearance = @(__original) function()
	{
		__original();

		// Re-entry guard: if setDirty inside this ever re-triggers updateAppearance, bail (belt
		// and braces against the freeze we hit before; the Valkyrie flow doesn't actually loop).
		if (::Remilia.InContainerUpdate)
		{
			return;
		}
		::Remilia.InContainerUpdate = true;

		try
		{
			if (("Actor" in this.m) && this.m.Actor != null && !this.m.Actor.isNull())
			{
				local actor = this.m.Actor.get();
				local brush = ::Remilia.getSkinBrushFor(actor);
				if (brush != null)
				{
					if (("Appearance" in this.m) && this.m.Appearance != null)
					{
						::Remilia.applySkinToAppearance(this.m.Appearance, brush);
					}
					::Remilia.applySkinToActor(actor, true);
				}
			}
		}
		catch (e) { ::Remilia.skinLog("updateAppearance ERROR: " + e); }

		::Remilia.InContainerUpdate = false;
	}
});

// Dead pose: refresh the sprite skin when the skinned actor dies (so the bust swaps to _dead).
::Remilia.MH.hook("scripts/entity/tactical/player", function(q) {
	q.onDeath = @(__original) function( _killer, _skill, _tile, _fatalityType )
	{
		try
		{
			if (("Flandre" in ::getroottable())
				&& ("isFlandreActor" in ::Flandre)
				&& ::Flandre.isFlandreActor(this))
			{
				local flags = this.getFlags();
				if (flags != null && flags.has("remilia.skin") && flags.get("remilia.skin") == "flandre_g2")
				{
					flags.set("remilia.skin", "flandre_p2");
					try { ::Flandre.log("death skin normalized: flandre_g2 -> flandre_p2"); } catch (eLog) {}
				}
			}
		}
		catch (e0) {}

		__original(_killer, _skill, _tile, _fatalityType);
		try
		{
			if (::Remilia.getSkinBrushFor(this) != null)
			{
				::Remilia.applySkinToActor(this, true);
			}
		}
		catch (e) {}
	}
});
