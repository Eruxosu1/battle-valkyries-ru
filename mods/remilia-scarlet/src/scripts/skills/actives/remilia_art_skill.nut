// Shared Remilia art definition factory. Concrete skills inherit the native skill class directly
// and ask this factory for their behaviour, keeping Modern Hooks out of a custom inheritance chain.
// All behaviour (targeting, preview, cost, damage/heal) is driven by the art's spec in
// ::Remilia.Config.Arts[ArtKey]. Shapes: target, self_aoe, self_heal, line, cone,
// cone_behind, leap, leap_aoe.
::Remilia.makeArtSkillDefinition <- function( _artKey )
{
	return {
	m = {
		ArtKey = _artKey
	},

	function getSpec()
	{
		return ::Remilia.Config.Arts[this.m.ArtKey];
	}

	function getRequiredPhase()
	{
		if (this.m.ArtKey == "BloodBat" || this.m.ArtKey == "BloodRiver" || this.m.ArtKey == "ForeverScarlet")
		{
			return ::Remilia.Phase.New;
		}

		if (this.m.ArtKey == "RedMoonArrival" || this.m.ArtKey == "Gungnir" || this.m.ArtKey == "NightlessCastle")
		{
			return ::Remilia.Phase.Red;
		}

		return ::Remilia.Phase.Young;
	}

	function getRequiredPhaseName()
	{
		return ::Remilia.getPhaseName(this.getRequiredPhase());
	}

	function create()
	{
		local spec = this.getSpec();

		this.m.ID = "actives.remilia_" + this.m.ArtKey;
		this.m.Name = spec.Name;
		this.m.Description = spec.Desc;
		this.m.Icon = ("Icon" in spec) ? spec.Icon : "skills/status_effect_01.png";
		// Must set a disabled icon too, or the button renders blank when unaffordable (low AP).
		this.m.IconDisabled = ("IconDisabled" in spec) ? spec.IconDisabled : "skills/status_effect_01_bw.png";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.Active;
		this.m.Order = this.Const.SkillOrder.Last;
		this.m.IsActive = true;
		this.m.IsStacking = false;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsVisibleTileNeeded = false;
		this.m.IsSerialized = false;
		this.m.ActionPointCost = spec.AP;
		this.m.FatigueCost = spec.Fatigue;

		local shape = spec.Shape;
		local hasDamage = shape != "self_heal";
		try { if (("DirectDamage" in spec) && !spec.DirectDamage) hasDamage = false; } catch (e) {}
		this.m.IsAttack = hasDamage;

		if (shape == "self_heal")
		{
			this.m.IsTargeted = false;
			this.m.IsTargetingActor = false;
			this.m.MinRange = 0;
			this.m.MaxRange = 0;
		}
		else if (shape == "self_aoe")
		{
			this.m.IsTargeted = true;
			this.m.IsTargetingActor = false;
			this.m.IsAOE = true;
			this.m.MinRange = 1;
			this.m.MaxRange = spec.Radius;
		}
		else if (shape == "leap")
		{
			this.m.IsTargeted = true;
			this.m.IsTargetingActor = true;
			this.m.IsAOE = false;
			this.m.IsDisengagement = true;   // leaping away doesn't provoke attacks
			this.m.MinRange = 1;
			this.m.MaxRange = spec.Range;
		}
		else if (shape == "leap_aoe")
		{
			this.m.IsTargeted = true;
			this.m.IsTargetingActor = false;
			this.m.IsAOE = true;
			this.m.IsDisengagement = true;   // leaping away doesn't provoke attacks
			this.m.MinRange = 1;
			this.m.MaxRange = spec.Range;
		}
		else if (shape == "target")
		{
			this.m.IsTargeted = true;
			this.m.IsTargetingActor = true;
			this.m.IsAOE = false;
			this.m.MinRange = 1;
			this.m.MaxRange = spec.Range;
		}
		else // line, cone, cone_behind: aim at an adjacent enemy to set the direction
		{
			this.m.IsTargeted = true;
			this.m.IsTargetingActor = true;
			this.m.IsAOE = true;
			this.m.MinRange = 1;
			this.m.MaxRange = 1;
		}
	}

	function isUsable()
	{
		if (!this.skill.isUsable())
		{
			return false;
		}

		local spec = this.getSpec();
		local user = this.getContainer().getActor();

		if (::Remilia.getPhase() < this.getRequiredPhase())
		{
			return false;
		}

		if (!::Remilia.canUseBloodArtByEquipment(user, this.m.ArtKey))
		{
			return false;
		}

		if (this.m.ArtKey == "Gungnir")
		{
			try
			{
				if (user != null && user.getSkills().hasSkill("effects.remilia_gungnir_used"))
				{
					return false;
				}
			}
			catch (e)
			{
				return false;
			}
		}

		if (this.m.ArtKey == "NightlessCastle")
		{
			try
			{
				if (user != null && user.getSkills().hasSkill("effects.remilia_nightless_castle_used"))
				{
					return false;
				}
			}
			catch (e)
			{
				return false;
			}
		}

		if (("FirstKindredOnly" in spec) && spec.FirstKindredOnly)
		{
			if (::Remilia.getKindredRank(user) != 1)
			{
				return false;
			}
		}

		return true;
	}

	// The tiles this cast will affect, given who's aiming and where. Empty for self_heal.
	function getAffectedTiles( _user, _targetTile )
	{
		local spec = this.getSpec();

		switch (spec.Shape)
		{
			case "self_aoe":     return ::Remilia.getTilesAround(_user.getTile(), spec.Radius);
			case "line":         return ::Remilia.getLineTiles(_user, _targetTile, spec.Length);
			case "cone":         return ::Remilia.getConeTiles(_user, _targetTile);
			case "cone_behind":  return ::Remilia.getConeBehindTiles(_user, _targetTile);
			case "leap":         return _targetTile != null ? [_targetTile] : [];
			case "leap_aoe":
			{
				local landing = ::Remilia.getLeapLandingTile(_user, _targetTile);
				return landing != null ? ::Remilia.getTilesAround(landing, spec.Radius) : [];
			}
			case "target":       return _targetTile != null ? [_targetTile] : [];
		}

		return [];
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
		{
			return false;
		}

		local spec = this.getSpec();

		if (spec.Shape == "self_aoe")
		{
			return _originTile.getDistanceTo(_targetTile) <= spec.Radius;
		}

		if (spec.Shape == "leap_aoe")
		{
			if (!_targetTile.IsEmpty)
			{
				return false;
			}

			if (_originTile.getDistanceTo(_targetTile) > spec.Range)
			{
				return false;
			}

			return ::Math.abs(_targetTile.Level - _originTile.Level) <= 1;
		}

		// target / leap / line / cone / cone_behind: must aim at an enemy within range.
		if (!_targetTile.IsOccupiedByActor)
		{
			return false;
		}

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null || target.isAlliedWith(user))
		{
			return false;
		}

		local maxDist = (spec.Shape == "leap" || spec.Shape == "leap_aoe" || spec.Shape == "target") ? spec.Range : 1;
		return _originTile.getDistanceTo(_targetTile) <= maxDist;
	}

	function onTargetSelected( _targetTile )
	{
		local user = this.getContainer().getActor();
		if (user == null || !user.isPlacedOnMap())
		{
			return;
		}

		foreach( tile in this.getAffectedTiles(user, _targetTile) )
		{
			this.Tactical.getHighlighter().addOverlayIcon(this.Const.Tactical.Settings.AreaOfEffectIcon, tile, tile.Pos.X, tile.Pos.Y);
		}

		// For a leap, also show where the caster will land.
		if (this.getSpec().Shape == "leap" || this.getSpec().Shape == "leap_aoe")
		{
			local landing = ::Remilia.getLeapLandingTile(user, _targetTile);
			if (landing != null)
			{
				this.Tactical.getHighlighter().addOverlayIcon(this.Const.Tactical.Settings.AreaOfEffectIcon, landing, landing.Pos.X, landing.Pos.Y);
			}
		}
	}

	function isDirectDamageSpec( _spec )
	{
		try { if (("DirectDamage" in _spec) && !_spec.DirectDamage) return false; } catch (e) {}
		return _spec.Shape != "self_heal";
	}

	function getBaseDamageMin( _spec )
	{
		try { if ("BaseDamageMin" in _spec) return _spec.BaseDamageMin; } catch (e) {}
		try { return _spec.BaseDamage; } catch (e) {}
		return 0;
	}

	function getBaseDamageMax( _spec )
	{
		try { if ("BaseDamageMax" in _spec) return _spec.BaseDamageMax; } catch (e) {}
		try { return _spec.BaseDamage; } catch (e) {}
		return 0;
	}

	function getDamagePreview( _user, _spec, _consumed )
	{
		local lo = ::Math.floor(::Remilia.computeArtDamageForKey(_user, this.getBaseDamageMin(_spec), _consumed, this.m.ArtKey));
		local hi = ::Math.floor(::Remilia.computeArtDamageForKey(_user, this.getBaseDamageMax(_spec), _consumed, this.m.ArtKey));

		if (hi < lo)
		{
			local tmp = lo;
			lo = hi;
			hi = tmp;
		}

		return { Min = lo, Max = hi };
	}

	function formatAmountRange( _range )
	{
		if (_range.Min == _range.Max)
		{
			return "" + _range.Min;
		}
		return _range.Min + "-" + _range.Max;
	}

	function rollDamage( _user, _spec, _consumed )
	{
		local lo = this.getBaseDamageMin(_spec);
		local hi = this.getBaseDamageMax(_spec);
		if (hi < lo)
		{
			local tmp = lo;
			lo = hi;
			hi = tmp;
		}

		local rolled = lo == hi ? lo : ::Math.rand(lo, hi);
		return ::Remilia.computeArtDamageForKey(_user, rolled, _consumed, this.m.ArtKey);
	}

	function getScalingStatName()
	{
		if (this.m.ArtKey == "Gungnir") return "none";
		if (this.m.ArtKey == "BloodBat" || this.m.ArtKey == "RedMoonArrival" || this.m.ArtKey == "NightlessCastle" || this.m.ArtKey == "Hunting") return "Initiative";
		if (this.m.ArtKey == "VampireSting" || this.m.ArtKey == "Slash" || this.m.ArtKey == "Sanguine") return "Melee Skill";
		if (this.m.ArtKey == "BloodMark" || this.m.ArtKey == "BloodRiver" || this.m.ArtKey == "ForeverScarlet" || this.m.ArtKey == "Impaled" || this.m.ArtKey == "Ecstasy") return "Ranged Skill";
		return "Higher attack skills";
	}

	function addBleedTooltip( _ret )
	{
		local user = this.getContainer().getActor();
		if (this.m.ArtKey == "VampireSting")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.VampireStingBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "Bleeding：[color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.VampireStingBleedTurns + "[/color] turns" });
		}
		else if (this.m.ArtKey == "BloodMark")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.BloodMarkBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "Bleeding：[color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodMarkBleedTurns + "[/color] turns" });
			_ret.push({ id = 21, type = "text", icon = "ui/icons/special.png", text = "Blood Mark lasts [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodMarkTurns + "[/color] turns; Remilia ignores armor when attacking Blood Mark targets" });
		}
		else if (this.m.ArtKey == "BloodBat")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.BloodBatBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "Around the drop point Bleeding: [color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodBatBleedTurns + "[/color] turns" });
		}
		else if (this.m.ArtKey == "BloodRiver")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.BloodRiverBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "RangeBleeding:[color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodRiverBleedTurns + "[/color] turns" });
			_ret.push({ id = 21, type = "text", icon = "ui/icons/special.png", text = "Also applies Blood Mark for [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.BloodRiverMarkTurns + "[/color] turns" });
		}
		else if (this.m.ArtKey == "RedMoonArrival")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.RedMoonArrivalBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "Around the drop point Bleeding: [color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.RedMoonArrivalBleedTurns + "[/color] turns" });
		}
		else if (this.m.ArtKey == "NightlessCastle")
		{
			local bleed = ::Remilia.computeArtEffectValue(user, ::Remilia.Config.NightlessCastleBleedDamage, this.m.ArtKey);
			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png", text = "RangeBleeding:[color=" + this.Const.UI.Color.NegativeValue + "]" + bleed + "[/color] life/turn, duration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.NightlessCastleBleedTurns + "[/color] turns" });
			_ret.push({ id = 21, type = "text", icon = "ui/icons/special.png", text = "Weaken the enemy's offense and defense [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.NightlessCastleDebuff + "%[/color] and try to stun" });
		}
	}

	function getTooltip()
	{
		local spec = this.getSpec();
		local user = this.getContainer().getActor();
		local isHeal = spec.Shape == "self_heal";
		local baseAmount = isHeal ? spec.BaseHeal : spec.BaseDamage;
		local consumed = ::Math.min(spec.MaxCost, ::Math.max(spec.MinCost, ::Remilia.getPool()));
		local amount = isHeal ? ::Math.floor(::Remilia.computeArtDamageForKey(user, baseAmount, consumed, this.m.ArtKey))
		                      : this.formatAmountRange(this.getDamagePreview(user, spec, consumed));

		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + spec.AP + "[/color] Action Points" },
			{ id = 4, type = "text", icon = "ui/icons/fatigue.png", text = "Costs [color=" + this.Const.UI.Color.NegativeValue + "]" + spec.Fatigue + "[/color] Fatigue" }
		];
		if (spec.MaxCost > 0)
		{
			ret.push({ id = 5, type = "text", icon = "ui/icons/special.png", text = "Consumption [color=#e63946]" + spec.MinCost + "–" + spec.MaxCost + "[/color] Blood (the shortfall is paid by health points)" });
		}

		if (isHeal)
		{
			ret.push({ id = 6, type = "text", icon = "ui/icons/special.png", text = "About recovery [color=" + this.Const.UI.Color.PositiveValue + "]" + amount + "[/color] health" });
		}
		else if (this.isDirectDamageSpec(spec))
		{
			ret.push({ id = 6, type = "text", icon = "ui/icons/regular_damage.png", text = "ca. [color=" + this.Const.UI.Color.PositiveValue + "]" + amount + "[/color] damage" });
			local armorRuleText = this.m.ArtKey == "Gungnir"
				? "Gungnir always ignores armor; other Remilia Blood Arts ignore armor against Bleeding or Blood Marked targets"
				: "Ignores armor against Bleeding or Blood Marked targets; has no inherent armor damage or armor penetration bonus";
			ret.push({ id = 22, type = "text", icon = "ui/icons/armor_damage.png", text = "Armor Damage [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.pctOf(::Remilia.Config.ArtArmorDamageMult) + "%[/color] (ratio of damage done to armor)" });
			ret.push({ id = 23, type = "text", icon = "ui/icons/direct_damage.png", text = "Armor Penetration [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.pctOf(::Remilia.Config.ArtDefaultDirectDamage) + "%[/color] (the proportion of directly hitting life regardless of armor)" });
			ret.push({ id = 24, type = "text", icon = "ui/icons/special.png", text = armorRuleText });
		}

		this.addBleedTooltip(ret);
		::Remilia.appendArtHitTooltip(ret, this, this.Const);

		if (this.m.ArtKey != "Gungnir")
		{
			ret.push({ id = 12, type = "text", icon = "ui/icons/special.png", text = "Blood ArtPower increases with level; exceeds [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.ArtStatOverflowThreshold + "[/color] of" + this.getScalingStatName() + "Will be converted into additional damage." });
		}
		else
		{
			ret.push({ id = 12, type = "text", icon = "ui/icons/special.png", text = "Fixed damage, not affected by level, attribute and stage damage increase." });
		}

		local requiredPhase = this.getRequiredPhase();
		if (::Remilia.getPhase() < requiredPhase)
		{
			ret.push({ id = 9, type = "text", icon = "ui/tooltips/warning.png", text = "Need to enter [color=" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.getPhaseName(requiredPhase) + "It can only be cast after the [/color] stage." });
		}

		if (!::Remilia.canUseBloodArtByEquipment(user, this.m.ArtKey))
		{
			ret.push({ id = 14, type = "text", icon = "ui/tooltips/warning.png", text = "Pride of the Night King is not in effect: New Moon and Red MoonBlood Art cannot be cast when holding items in the main or off-hand hands." });
		}

		if (this.m.ArtKey == "Gungnir")
		{
			ret.push({ id = 8, type = "text", icon = "ui/tooltips/warning.png", text = "Can only be used once per battle." });
		}
		else if (this.m.ArtKey == "NightlessCastle")
		{
			ret.push({ id = 8, type = "text", icon = "ui/tooltips/warning.png", text = "Can only be used once per battle. Will not move position." });
			try
			{
				if (user != null && user.getSkills().hasSkill("effects.remilia_nightless_castle_used"))
				{
					ret.push({ id = 10, type = "text", icon = "ui/tooltips/warning.png", text = "This battle has already begun Scarlet Nightless Castle." });
				}
			}
			catch (e) {}
		}

		if (("FirstKindredOnly" in spec) && spec.FirstKindredOnly && ::Remilia.getKindredRank(user) != 1)
		{
			ret.push({ id = 7, type = "text", icon = "ui/tooltips/warning.png", text = "Only the original Kindred can be cast." });
		}

		return ret;
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null || !_user.isAlive())
		{
			return false;
		}

		local spec = this.getSpec();
		if (::Remilia.getPhase() < this.getRequiredPhase())
		{
			return false;
		}

		if (!::Remilia.canUseBloodArtByEquipment(_user, this.m.ArtKey))
		{
			return false;
		}

		if (this.m.ArtKey == "Gungnir" && _user.getSkills().hasSkill("effects.remilia_gungnir_used"))
		{
			return false;
		}

		if (this.m.ArtKey == "NightlessCastle" && _user.getSkills().hasSkill("effects.remilia_nightless_castle_used"))
		{
			return false;
		}

		if (spec.Shape != "self_heal" && _targetTile == null)
		{
			return false;
		}

		if (spec.Shape == "target")
		{
			local previewTarget = _targetTile.getEntity();
			if (previewTarget == null)
			{
				return false;
			}
		}

		local consumed = ::Remilia.payBloodCost(_user, spec.MinCost, spec.MaxCost);

		if (_user.isPlacedOnMap())
		{
			this.spawnIcon("status_effect_01", _user.getTile());
		}

		if (spec.Shape == "self_heal")
		{
			local heal = ::Math.floor(::Remilia.computeArtDamageForKey(_user, spec.BaseHeal, consumed, this.m.ArtKey));
			_user.setHitpoints(::Math.min(_user.getHitpointsMax(), _user.getHitpoints() + heal));
			return true;
		}

		local dmg = this.rollDamage(_user, spec, consumed);
		dmg = ::Math.floor(dmg);

		if (spec.Shape == "target")
		{
			local target = _targetTile != null ? _targetTile.getEntity() : null;
			if (target == null) return false;

			if (this.m.ArtKey == "Gungnir")
			{
				if (_user.getSkills().hasSkill("effects.remilia_gungnir_used")) return false;
				::Remilia.dealArtDamage(_user, target, ::Remilia.Config.GungnirDamage, this);
				_user.getSkills().add(::new("scripts/skills/effects/remilia_gungnir_used_effect"));
				return true;
			}

			if (this.isDirectDamageSpec(spec))
			{
				::Remilia.dealArtDamage(_user, target, dmg, this);
			}

			if (this.m.ArtKey == "VampireSting")
			{
				::Remilia.applyCustomBleed(target, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.VampireStingBleedDamage, this.m.ArtKey), ::Remilia.Config.VampireStingBleedTurns);
			}
			else if (this.m.ArtKey == "BloodMark")
			{
				::Remilia.logArtHit(_user, target, this);
				::Remilia.applyEffectByScript(target, "scripts/skills/effects/remilia_blood_mark_effect", function(e) {
					e.setTurns(::Remilia.Config.BloodMarkTurns);
				});
				::Remilia.applyCustomBleed(target, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.BloodMarkBleedDamage, this.m.ArtKey), ::Remilia.Config.BloodMarkBleedTurns);
			}
			else if (this.m.ArtKey == "ForeverScarlet")
			{
				if (::Remilia.canUseRemiliaArtLifesteal(_user, this))
				{
					local heal = ::Math.ceil(dmg * ::Remilia.Config.ForeverScarletLifesteal * ::Remilia.getArtLifestealMult(_user));
					_user.setHitpoints(::Math.min(_user.getHitpointsMax(), _user.getHitpoints() + heal));
				}
				::Remilia.applyEffectByScript(_user, "scripts/skills/effects/remilia_forever_scarlet_effect", function(e) {
					e.setStats(::Remilia.Config.ForeverScarletTurns, ::Remilia.Config.ForeverScarletReduction);
				});
			}

			return true;
		}

		if (spec.Shape == "leap" || spec.Shape == "leap_aoe")
		{
			local target = null;
			try { if (_targetTile != null && _targetTile.IsOccupiedByActor) target = _targetTile.getEntity(); } catch (e) {}
			local affectedTiles = this.getAffectedTiles(_user, _targetTile);

			local landing = ::Remilia.getLeapLandingTile(_user, _targetTile);
			if (landing != null)
			{
				::Remilia.teleportWithDarkflight(this, _user, landing);
			}

			if (spec.Shape == "leap" && target != null)
			{
				::Remilia.dealArtDamage(_user, target, dmg, this);
			}
			else if (spec.Shape == "leap_aoe")
			{
				foreach( actor in ::Remilia.getActorsOnTiles(affectedTiles, _user) )
				{
					::Remilia.dealArtDamage(_user, actor, dmg, this);
					if (this.m.ArtKey == "BloodBat")
					{
						::Remilia.applyCustomBleed(actor, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.BloodBatBleedDamage, this.m.ArtKey), ::Remilia.Config.BloodBatBleedTurns);
					}
					else if (this.m.ArtKey == "RedMoonArrival")
					{
						::Remilia.applyCustomBleed(actor, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.RedMoonArrivalBleedDamage, this.m.ArtKey), ::Remilia.Config.RedMoonArrivalBleedTurns);
					}
				}
			}

			return true;
		}

		foreach( actor in ::Remilia.getActorsOnTiles(this.getAffectedTiles(_user, _targetTile), _user) )
		{
			::Remilia.dealArtDamage(_user, actor, dmg, this);
			if (this.m.ArtKey == "BloodRiver")
			{
				::Remilia.applyEffectByScript(actor, "scripts/skills/effects/remilia_blood_mark_effect", function(e) {
					e.setTurns(::Remilia.Config.BloodRiverMarkTurns);
				});
				::Remilia.applyCustomBleed(actor, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.BloodRiverBleedDamage, this.m.ArtKey), ::Remilia.Config.BloodRiverBleedTurns);
			}
			else if (this.m.ArtKey == "NightlessCastle")
			{
				::Remilia.applyCustomBleed(actor, _user, ::Remilia.computeArtEffectValue(_user, ::Remilia.Config.NightlessCastleBleedDamage, this.m.ArtKey), ::Remilia.Config.NightlessCastleBleedTurns);
				::Remilia.applyEffectByScript(actor, "scripts/skills/effects/remilia_nightless_castle_effect", function(e) {
					e.setStats(::Remilia.Config.NightlessCastleDebuffTurns, ::Remilia.Config.NightlessCastleDebuff);
				});
				try
				{
					if (!actor.getCurrentProperties().IsImmuneToStun && ::Math.rand(1, 100) <= ::Remilia.Config.NightlessCastleStunChance)
					{
						::Remilia.applyEffectByScript(actor, "scripts/skills/effects/remilia_stunned_effect", function(e) {
							e.setTurns(1);
						});
					}
				}
				catch (e) {}
			}
		}

		if (this.m.ArtKey == "NightlessCastle")
		{
			try
			{
				_user.setHitpoints(_user.getHitpointsMax());
				_user.getSkills().removeByType(this.Const.SkillType.TemporaryInjury);
				if (!_user.getSkills().hasSkill("effects.remilia_nightless_castle_used"))
				{
					_user.getSkills().add(::new(::Remilia.Config.NightlessCastleUsedEffectScript));
				}
				_user.getSkills().update();
			}
			catch (e) {}
		}

		return true;
	}
	};
};
