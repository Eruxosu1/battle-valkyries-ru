// Background for the Remilia origin protagonist: the Scarlet Devil Mansion's mistress.
// The rank bonus and the Blood Arts come from the Remilia/Kindred trait, granted by the origin.
this.remilia_elder_kindred_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},

	function create()
	{
		this.character_background.create();

		this.m.ID = "background.remilia_elder_kindred";
		this.m.Name = "Mistress of the Scarlet Devil Mansion";
		this.m.Icon = "ui/backgrounds/remilia_lorelei.png";
		this.m.HiringCost = 0;
		this.m.DailyCost = 0;
		this.m.DailyCostMult = 1.0;
		this.m.Level = ::Remilia.Config.OriginStartLevel;
		this.m.IsCombatBackground = true;
		this.m.Names = ["Remilia"];
		this.m.LastNames = ["Scarlet"];
		this.m.Titles = ["Mistress of the Scarlet Devil Mansion"];
		this.m.ExcludedTalents = [];

		// Vanilla BB has no Const.Faces.PrettyFemale (Legends-only). Use a vanilla face pool so
		// create() always completes and the actor receives real head/body sprites for death.
		try { this.m.Faces = this.Const.Faces.AllMale; } catch (e) {}
		try { this.m.Hairs = this.Const.Hair.AllFemale; } catch (e) {}
		try { this.m.HairColors = this.Const.HairColors.All; } catch (e) {}
		this.m.Beards = null;
		this.m.BeardChance = 0;
		try { this.m.Bodies = this.Const.Bodies.NorthernFemale; } catch (e) {}
		try { this.m.BackgroundType = this.Const.BackgroundType.Female; } catch (e) {}
	}

	function onBuildDescription()
	{
		return "Remilia·Scarlet, the owner of Scarlet Devil Mansion, is also the source of this vampire clan. The battlefield in a foreign land is rougher than in Gensokyo, but blood will still respond to her orders. The blood will awaken Red Moon, the Lord of Nightless Castle.";
	}

	function onChangeAttributes()
	{
		local a = ::Remilia.Config.OriginBackgroundAttributes;

		return {
			Hitpoints     = [a.Hitpoints, a.Hitpoints],
			Bravery       = [a.Bravery, a.Bravery],
			Stamina       = [a.Stamina, a.Stamina],
			MeleeSkill    = [a.MeleeSkill, a.MeleeSkill],
			RangedSkill   = [a.RangedSkill, a.RangedSkill],
			MeleeDefense  = [a.MeleeDefense, a.MeleeDefense],
			RangedDefense = [a.RangedDefense, a.RangedDefense],
			Initiative    = [a.Initiative, a.Initiative]
		};
	}

	function onCombatStarted()
	{
		local actor = this.getContainer().getActor();
		actor.m.Sound[this.Const.Sound.ActorEvent.NoDamageReceived] = [
			"sounds/humans/remilia/remilia_light01.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.DamageReceived] = [
			"sounds/humans/remilia/remilia_pain01.wav",
			"sounds/humans/remilia/remilia_pain02.wav",
			"sounds/humans/remilia/remilia_pain03.wav",
			"sounds/humans/remilia/remilia_pain04.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Death] = [
			"sounds/humans/remilia/remilia_death01.wav",
			"sounds/humans/remilia/remilia_death02.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Fatigue] = [
			"sounds/humans/remilia/remilia_fatigue01.wav",
			"sounds/humans/remilia/remilia_fatigue02.wav",
			"sounds/humans/remilia/remilia_fatigue03.wav",
			"sounds/humans/remilia/remilia_fatigue04.wav",
			"sounds/humans/remilia/remilia_fatigue05.wav"
		];
		actor.m.Sound[this.Const.Sound.ActorEvent.Flee] = [
			"sounds/humans/remilia/remilia_flee01.wav",
			"sounds/humans/remilia/remilia_flee02.wav",
			"sounds/humans/remilia/remilia_flee03.wav",
			"sounds/humans/remilia/remilia_flee04.wav",
			"sounds/humans/remilia/remilia_flee05.wav",
			"sounds/humans/remilia/remilia_flee06.wav"
		];
	}

	// Inject the unlockable Blood Art perks into the Legends perk tree. addPerk internally
	// re-calls getPerkTree, so a re-entry guard (::Remilia.IsBuildingTree) prevents infinite
	// recursion (same technique the Battle Valkyries mod uses).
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
						// addPerk(perk, preferredRow) places it on the given tier row.
						this.addPerk(::Legends.Perk[p.Const], ("Row" in p) ? p.Row : 0);
					}
				}

				// Guaranteed Legends perk groups. This is the "whole tree" path, separate from
				// free starting perks granted by the origin script.
				if ("GuaranteedPerkTrees" in ::Remilia.Config && "Const" in ::getroottable() && "Perks" in ::Const)
				{
					foreach( name in ::Remilia.Config.GuaranteedPerkTrees )
					{
						if ((name in ::Const.Perks) && ::Const.Perks[name] != null && ("Tree" in ::Const.Perks[name]))
						{
							this.addPerkGroup(::Const.Perks[name].Tree);
						}
						else
						{
							::Remilia.log("missing guaranteed perk tree: " + name);
						}
					}
				}

				// Guaranteed standard perks (like the Valkyries' guaranteed set).
				if ("GuaranteedPerks" in ::Remilia.Config)
				{
					foreach( name in ::Remilia.Config.GuaranteedPerks )
					{
						if ((name in ::Legends.Perk) && ::Legends.Perk[name] != null)
						{
							this.addPerk(::Legends.Perk[name]);
						}
					}
				}

				// Some requested tree groups contain perks Remilia should not be able to take.
				if ("ExcludedPerks" in ::Remilia.Config && this.m.PerkTreeMap != null)
				{
					foreach( name in ::Remilia.Config.ExcludedPerks )
					{
						if ((name in ::Legends.Perk) && ::Legends.Perk[name] != null)
						{
							this.removePerk(::Legends.Perk[name]);
						}
					}
				}

				// Strip whole default perk groups Remilia should not have (e.g. Fists/徒手).
				if ("RemovedPerkTrees" in ::Remilia.Config && this.m.PerkTreeMap != null)
				{
					foreach( name in ::Remilia.Config.RemovedPerkTrees )
					{
						if ((name in ::Const.Perks) && ::Const.Perks[name] != null && ("Tree" in ::Const.Perks[name]))
						{
							this.removePerkGroup(::Const.Perks[name]);
						}
					}
				}
			}
			catch (e)
			{
				::Remilia.log("perk tree inject error: " + e);
			}

			::Remilia.IsBuildingTree = false;
			tree = this.character_background.getPerkTree();
		}

		return tree;
	}
});
