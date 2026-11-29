// Background for the challenge origin's protagonist: a "Wandering Kindred" - a random, lesser
// Kindred turned by another's hand and left alone. Random male/female appearance and ordinary rolled
// stats (the Kindred trait provides the power); it injects the Blood Art perk tree so the arts can
// still be unlocked, but grants NO guaranteed perks (unlike the First Kindred's Elder background).
this.remilia_wandering_kindred_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},

	function create()
	{
		this.character_background.create();

		this.m.ID = "background.remilia_wandering_kindred";
		this.m.Name = "WanderingKindred";
		this.m.Icon = "skills/status_effect_01.png";   // bleed placeholder - swap for real art later
		this.m.HiringCost = 0;
		this.m.DailyCost = 0;
		this.m.DailyCostMult = 1.0;
		this.m.IsCombatBackground = true;

		// Random gender/appearance (each Wandering Kindred rolls male or female). Must set the full
		// pools or the character renders headless.
		if (this.Math.rand(1, 2) == 1)
		{
			try { this.m.Faces = this.Const.Faces.AllMale; } catch (e) {}
			try { this.m.Hairs = this.Const.Hair.AllMale; } catch (e) {}
			try { this.m.HairColors = this.Const.HairColors.All; } catch (e) {}
			try { this.m.Beards = this.Const.Beards.All; } catch (e) {}
			this.m.BeardChance = 50;
			try { this.m.Bodies = this.Const.Bodies.AllMale; } catch (e) {}
			try { this.m.BackgroundType = this.Const.BackgroundType.Combat; } catch (e) {}
		}
		else
		{
			// Vanilla BB has no Const.Faces.PrettyFemale; the custom portrait covers the
			// visual result, but the engine still needs a valid face pool for corpse sprites.
			try { this.m.Faces = this.Const.Faces.AllMale; } catch (e) {}
			try { this.m.Hairs = this.Const.Hair.AllFemale; } catch (e) {}
			try { this.m.HairColors = this.Const.HairColors.All; } catch (e) {}
			this.m.Beards = null;
			this.m.BeardChance = 0;
			try { this.m.Bodies = this.Const.Bodies.NorthernFemale; } catch (e) {}
			try { this.m.BackgroundType = this.Const.BackgroundType.Female; } catch (e) {}
		}
	}

	function onBuildDescription()
	{
		return "A low-level Kindred far away from the source of his bloodline. He was transformed by others and wandered alone. Although not as powerful as the elders, the blood will still answer the call, and Blood Art will eventually be learned over the years.";
	}
	// (Attributes are set directly by the Fourth Kindred scenario so the FINAL sheet lands in the
	// configured ranges - the Kindred trait bonus is subtracted from the base there.)

	// Inject the unlockable Blood Art perks (no guaranteed perks). Same re-entry guard the Elder
	// background uses (addPerk re-calls getPerkTree).
	function getPerkTree()
	{
		local tree = this.character_background.getPerkTree();

		if (!::Remilia.IsBuildingTree && ("Legends" in ::getroottable()) && ("Perk" in ::Legends) && ("ArtPerks" in ::Remilia))
		{
			::Remilia.IsBuildingTree = true;

			try
			{
				foreach( p in ::Remilia.ArtPerks )
				{
					if ((p.Const in ::Legends.Perk) && ::Legends.Perk[p.Const] != null)
					{
						this.addPerk(::Legends.Perk[p.Const], ("Row" in p) ? p.Row : 0);
					}
				}
			}
			catch (e)
			{
				::Remilia.log("wandering perk tree inject error: " + e);
			}

			::Remilia.IsBuildingTree = false;
			tree = this.character_background.getPerkTree();
		}

		return tree;
	}
});

