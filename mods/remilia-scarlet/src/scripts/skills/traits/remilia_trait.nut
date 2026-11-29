// The Remilia trait: marks a character as a vampire. The actual lifesteal behaviour is
// applied by the hook in remilia/hooks/lifesteal.nut, which checks for this trait.
this.remilia_trait <- this.inherit("scripts/skills/traits/character_trait", {
	m = {},
	function create()
	{
		this.character_trait.create();
		this.m.ID = "trait.remilia";
		this.m.Name = "Kindred";   // 显示名由 getName 决定：仅蕾米莉亚为红魔馆主
		this.m.Icon = "ui/traits/remilia_kindred1.png";   // updated to match rank in onUpdate
		this.m.Description = "The master of Scarlet Devil Mansion, the vampire of fate and blood. The first generation Kindred gets all attributes +10; Blood Tide will promote her to upgrade between the three stages of Young Moon, New Moon, and Red Moon. After the battle, the moon phase and Blood Pool reset.";
		this.m.Excluded = [];
		this.m.Titles = [
			"Bloodthirsty",
			"Nightborn"
		];
	}

	// Shown as e.g. "Remilia (First Kindred)" once the rank system is available.
	function getName()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor != null && ("Remilia" in ::getroottable()) && ("getKindredRank" in ::Remilia))
			{
				local rankName = ::Remilia.getKindredRankName(::Remilia.getKindredRank(actor));
				// Only Remilia (First Kindred) carries the "Mistress of the Scarlet Devil Mansion" title; descendants show just their rank.
				if (::Remilia.isRemiliaActor(actor)) return "Mistress of the Scarlet Devil Mansion(" + rankName + "）";
				return rankName;
			}
		}
		catch (e) {}

		return this.m.Name;
	}

	// Description varies by generation. Watershed is rank 5: ranks 1-4 still get a (fading) stat
	// bonus, rank 5+ get none, so 5+ share one "Low levelKindred" line.
	function getDescription()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor != null && ("Remilia" in ::getroottable()) && ("getKindredRank" in ::Remilia))
			{
				if (::Remilia.isRemiliaActor(actor))
				{
					return "The master of Scarlet Devil Mansion, the vampire of fate and blood. The first generation Kindred has all attributes +10, and can be upgraded between the three stages of Young Moon, New Moon, and Red Moon; after the battle, the moon phase and Blood Pool are reset.";
				}
				if (::Remilia.getKindredRank(actor) < 5)
				{
					return "Dependents who inherit the Scarlet Devil Mansion bloodline are still full of bloodline power and still receive all attribute bonuses that decrease with rank.";
				}
				return "The low-level Kindred whose bloodline is already thin will no longer receive the vampire attribute bonus, and only has the instinct of blood-sucking, Blood Pool and hunger and thirst.";
			}
		}
		catch (e) {}
		return this.m.Description;
	}

	// The Kindred power: a flat bonus to every stat, scaled by Kindred rank (First = full).
	function onUpdate( _properties )
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null || !("Remilia" in ::getroottable()) || !("getKindredStatBonus" in ::Remilia))
			{
				return;
			}

			// Keep the trait icon in sync with the Kindred rank.
			try { this.m.Icon = ::Remilia.getKindredIcon(::Remilia.getKindredRank(actor)); } catch (ic) {}

			// Net Kindred power = rank bonus. Phase bonuses are shown and applied by visible
			// battlefield status effects so the player can inspect them directly.
			local net = ::Remilia.getKindredStatBonus(actor);

			_properties.Hitpoints     += net;
			_properties.Stamina       += net;
			_properties.Initiative    += net;
			_properties.Bravery       += net;
			_properties.MeleeSkill    += net;
			_properties.RangedSkill   += net;
			_properties.MeleeDefense  += net;
			_properties.RangedDefense += net;

			// 全体血裔免疫夜晚 debuff。原版夜晚是 -2 视野、远程技能 ×0.7、远程防御 ×0.7；
			// 机制与原版魅魔 alp、恐狼、夜视药剂一致 —— 把 IsAffectedByNight 置 false，
			// night_effect.nut 的 onUpdate 会据此跳过全部惩罚，并自动把夜间图标隐藏。
			_properties.IsAffectedByNight = false;

			// 受伤（致残）阈值 ×2：需要两倍比例的伤害才会致残。
			// 引擎判定是 ThresholdToReceiveInjuryMult × 阈值 <= 伤害 / 最大生命，
			// 这个乘数在防御方身上，调高就更难受伤。第一血裔共用加成，全体血裔都有。
			_properties.ThresholdToReceiveInjuryMult *= ::Remilia.Config.KindredInjuryThresholdMult;

			// 初代血裔专属加成。
			// 远近技能原本还有额外 +5，已按最终确认版取消 —— 现在只靠上面的全属性 +10。
			if (::Remilia.isRemiliaActor(actor))
			{
				_properties.FatigueRecoveryRate += 3;
				_properties.Initiative          += 5;
				_properties.DamageTotalMult     *= 1.05;
				_properties.XPGainMult          *= 1.05;
			}

			try
			{
				_properties.MeleeSkill += ::Remilia.getHungerMeleeSkillBonus(actor);
				_properties.MeleeDamageMult *= ::Remilia.getHungerMeleeDamageMult(actor);
			}
			catch (hm) {}

			try
			{
				local burden = ::Remilia.getGenerationResponsibilityBurden(actor);
				if (burden > 0)
				{
					local flat = ::Math.floor(burden + 0.5);
					_properties.Hitpoints     -= flat;
					_properties.Stamina       -= flat;
					_properties.Initiative    -= flat;
					_properties.Bravery       -= flat;
					_properties.MeleeSkill    -= flat;
					_properties.RangedSkill   -= flat;
					_properties.MeleeDefense  -= flat;
					_properties.RangedDefense -= flat;

					local dmgPer = burden * ::Remilia.Config.ResponsibilityDamagePer;
					_properties.DamageTotalMult *= (1.0 - dmgPer);
					_properties.DamageReceivedTotalMult *= (1.0 + dmgPer);
				}
			}
			catch (gb) {}

			// First Kindred only: +1 max AP per 2 living Kindred on the field, stacked on top of
			// the phase AP floor (young 9 / new 12 / red 16, grace-gated).
			try
			{
				if (::Remilia.isRemiliaActor(actor))
				{
					local apFloor = 9;
					if (::Remilia.isGraceActive(actor))
					{
						_properties.Initiative += ::Remilia.Config.YoungMoonInitiativeBonus;   // 幼月基础月相加成
						local phase = ::Remilia.getPhase();
						if (phase >= ::Remilia.Phase.Red) apFloor = ::Remilia.Config.RedMoonActionPoints;
						else if (phase >= ::Remilia.Phase.New) apFloor = ::Remilia.Config.NewMoonActionPoints;
					}
					local apTarget = apFloor + ::Remilia.getFieldKindredApBonus();
					if (_properties.ActionPoints < apTarget) _properties.ActionPoints = apTarget;
				}
			}
			catch (apErr) {}
		}
		catch (e) {}
	}

	// At combat start, a starving Kindred with no higher Kindred present is lost to blood-frenzy;
	// otherwise show a Hunger status so it's visible on the battlefield.
	function onCombatStarted()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null) return;

			if ("tryApplyFrenzy" in ::Remilia)
			{
				::Remilia.tryApplyFrenzy(actor);
			}
			try { ::Remilia.refreshPhaseSkills(actor); } catch (ps) {}

			if (::Remilia.isHungerKindred(actor)
				&& !actor.getSkills().hasSkill("effects.remilia_frenzy")
				&& !actor.getSkills().hasSkill("effects.remilia_hunger_display"))
			{
				try { actor.getSkills().add(::new("scripts/skills/effects/remilia_hunger_display_effect")); }
				catch (de) {}
			}
		}
		catch (e) {}
	}

	// Re-check the frenzy each turn: a starving Kindred that has strayed out of a higher Kindred's
	// suppression range snaps mid-battle. (One-directional - tryApplyFrenzy only ever adds it.)
	function onTurnStart()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor != null && ("tryApplyFrenzy" in ::Remilia))
			{
				::Remilia.tryApplyFrenzy(actor);
			}
			try { ::Remilia.onRemiliaTurnStart(actor); } catch (ps) {}
			try
			{
				if (::Remilia.isRemiliaActor(actor) && actor.isPlacedOnMap())
				{
					foreach( enemy in ::Remilia.getEnemiesAround(actor, 1) )
					{
						::Remilia.applyEffectByScript(enemy, "scripts/skills/effects/remilia_blood_majesty_effect", function(e) {
							e.setStats(1, ::Remilia.Config.BloodMajestyPenalty);
						});
					}
				}
			}
			catch (auraErr) {}
		}
		catch (e) {}
	}

	// Hunger builds each day on the world map (this fires per brother via getSkills().onNewDay()).
	function onNewDay()
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor != null && ("processHungerDay" in ::Remilia))
			{
				::Remilia.processHungerDay(actor);
			}
			// Drive the Kindred-Hunters spawner (self-guards to run once per world day).
			try { if ("tickHunters" in ::Remilia) ::Remilia.tickHunters(); } catch (h) { try { ::Remilia.log("tickHunters error: " + h); } catch (h2) {} }
			// Drive the Rosenberg Ruin Castle (self-guards to run once per world day).
			try { if ("tickRosenbergCastle" in ::Remilia) ::Remilia.tickRosenbergCastle(); } catch (r) { try { ::Remilia.log("tickRosenbergCastle error: " + r); } catch (r2) {} }
		}
		catch (e) {}
	}

	// Finsterfang's "Blood-Drinking Steel": a kill made with the sword mends its durability by
	// FinsterfangRepairPercent of its maximum. (Handled here on the wielder because Finsterfang is
	// Kindred-only, so the killer always carries this trait.)
	function onTargetKilled( _targetEntity, _skill )
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null) return;
			local item = actor.getMainhandItem();
			if (item == null || item.getID() != "weapon.remilia_finsterfang") return;

			local cMax = item.getConditionMax();
			local repaired = item.getCondition() + cMax * ::Remilia.Config.FinsterfangRepairPercent / 100.0;
			if (repaired > cMax) repaired = cMax;
			item.setCondition(repaired);
		}
		catch (e) {}
	}

	// Every attack that draws blood opens (or refreshes) a bleeding wound on the target.
	// This fires on the attacker's skills after a hit resolves, so it is safe to add an
	// effect to the target here (unlike doing so mid damage-resolution).
	function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		try
		{
			if (_skill == null || !_skill.isAttack())
			{
				return;
			}

			if (_targetEntity == null || !_targetEntity.isAlive())
			{
				return;
			}

			if (_damageInflictedHitpoints < ::Remilia.Config.BleedMinDamage)
			{
				return;
			}

			// Some creatures cannot bleed (undead, constructs, etc.).
			try
			{
				if (_targetEntity.getCurrentProperties().IsImmuneToBleeding)
				{
					return;
				}
			}
			catch (e)
			{
			}

			::Remilia.applyBleed(_targetEntity, this.getContainer().getActor());
		}
		catch (e)
		{
			try { ::Remilia.log("trait onTargetHit error: " + e); } catch (e2) {}
		}
	}

	// Append a live "Blood" readout to the trait tooltip.
	function getTooltip()
	{
		local ret = this.character_trait.getTooltip();

		try
		{
			local actor = this.getContainer().getActor();

			if (actor != null && ("Remilia" in ::getroottable()) && ("getPool" in ::Remilia))
			{
				local bonus = ::Remilia.getKindredStatBonus(actor);
				local net = bonus;
				local netColor = net >= 0 ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue;
				local netText = (net >= 0 ? "+" : "") + net;

				ret.push({
					id = 98,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Level: [color=#e63946]" + ::Remilia.getKindredRankName(::Remilia.getKindredRank(actor)) + "[/color]"
				});
				ret.push({
					id = 99,
					type = "text",
					icon = "ui/icons/regular_damage.png",
					text = "All attributes [color=" + netColor + "]" + netText + "[/color]"
				});
				// 全体血裔（含下代）都免疫夜晚 debuff
				ret.push({ id = 103, type = "text", icon = "ui/icons/vision.png",
					text = "[color=" + this.Const.UI.Color.PositiveValue + "]Immune to night[/color]: unaffected by nighttime vision and ranged penalties" });

				ret.push({ id = 112, type = "text", icon = "ui/icons/armor_body.png",
					text = "[color=" + this.Const.UI.Color.PositiveValue + "]Extraordinary Being[/color]: Injury Threshold +"
						+ ::Remilia.pct(::Remilia.Config.KindredInjuryThresholdMult)
						+ "%, stun resistance +100% (requires twice the proportion of damage to become disabled; there is"
						+ ::Remilia.Config.KindredStunResistChance + "% probability resistance)" });

				if (::Remilia.isRemiliaActor(actor))
				{
					// 近战与远程技能额外 +5 已按最终确认版取消，只保留全属性 +10。
					ret.push({ id = 104, type = "text", icon = "ui/icons/fatigue.png",
						text = "Extra Recovery per Turn [color=" + this.Const.UI.Color.PositiveValue + "]+3[/color] fatigue value" });
					ret.push({ id = 105, type = "text", icon = "ui/icons/regular_damage.png",
						text = "Damage [color=" + this.Const.UI.Color.PositiveValue + "]+5%[/color]" });
					ret.push({ id = 106, type = "text", icon = "ui/icons/initiative.png",
						text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+5[/color]" });
					ret.push({ id = 107, type = "text", icon = "ui/icons/special.png",
						text = "Experience gained [color=" + this.Const.UI.Color.PositiveValue + "]+5%[/color]" });
					ret.push({ id = 110, type = "text", icon = "ui/icons/special.png",
						text = "Majesty: The melee skills and melee defense of enemies adjacent to Remilia are reduced." + ::Remilia.Config.BloodMajestyPenalty + "%; It will become invalid if it is separated from the adjacent area." });
				}
				if (::Remilia.isRemiliaActor(actor))
				{
					ret.push({
						id = 97,
						type = "text",
						icon = "ui/icons/action_points.png",
						text = "KindredMilitary Strength: For every [color=#e63946]2[/color] alive in the battle, the action point limit is Kindred [color=" + this.Const.UI.Color.PositiveValue + "]+1[/color] (current [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.getFieldKindredApBonus() + "[/color]）"
					});
				}
				if (::Remilia.isHungerKindred(actor))
				{
					local hunger = ::Remilia.getHunger(actor);
					local melee = ::Remilia.getHungerMeleeSkillBonus(actor);
					local dmg = ::Math.floor((::Remilia.getHungerMeleeDamageMult(actor) - 1.0) * 100.0 + 0.5);
					local burden = ::Math.floor(::Remilia.getGenerationResponsibilityBurden(actor) + 0.5);
					local detail = "Hungry: [color=" + ::Remilia.getHungerColor(hunger) + "]" + hunger + " / " + ::Remilia.Config.HungerMax + "（" + ::Remilia.getHungerStateName(hunger) + "）[/color]";
					if (melee != 0 || dmg != 0)
					{
						detail += ", melee skills" + (melee >= 0 ? "+" : "") + melee + ", melee damage" + (dmg >= 0 ? "+" : "") + dmg + "%";
					}
					if (burden > 0)
					{
						detail += ", the next generation’s bloodline is burdened -" + burden + "All attributes";
					}
					ret.push({
						id = 100,
						type = "text",
						icon = "ui/icons/special.png",
						text = detail
					});
					local hbase = ::Remilia.getHungerBaseRate(actor);
					local hrelief = ::Math.floor(::Remilia.getGenerationHungerReduction(actor) + 0.5);
					local hpenalty = ::Math.floor(::Remilia.getGenerationFrenzyPenalty(actor) + 0.5);
					local hactual = ::Remilia.getHungerPerDay(actor);
					local dailyText = "Daily Hunger and Thirst Growth: Basic [color=" + this.Const.UI.Color.NegativeValue + "]+" + hbase + "[/color]";
					if (hrelief > 0) dailyText += ", blood supply [color=" + this.Const.UI.Color.PositiveValue + "]-" + hrelief + "[/color]";
					if (hpenalty > 0) dailyText += ", heavy burden of blood [color=" + this.Const.UI.Color.NegativeValue + "]+" + hpenalty + "[/color]";
					dailyText += ", actual [color=" + this.Const.UI.Color.NegativeValue + "]+" + hactual + "[/color] (at least +1 daily)";
					ret.push({
						id = 89,
						type = "text",
						icon = "ui/icons/special.png",
						text = dailyText
					});
					ret.push({
						id = 95,
						type = "text",
						icon = "ui/icons/special.png",
						text = "Relieve blood thirst (in battle): Killing the enemy causes all Kindred -" + ::Remilia.Config.HungerPerKill + ";Every Bleeding enemy on the field causes all -" + ::Remilia.Config.HungerPerBleedingEnemyTurn + ";Vampire Fork Melee hits itself when activated -" + ::Remilia.Config.VampireForkHungerReliefOnHit + "。"
					});
					ret.push({
						id = 96,
						type = "text",
						icon = "ui/icons/special.png",
						text = "Relieve blood thirst (after battle/daily): At the end of the battle, each surviving Blood Bag causes all -" + ::Remilia.Config.BloodBagHungerRelief + ";Every healthy offspring Kindred (<50) this Kindred daily -" + ::Remilia.Config.HungerSireReduction + ", but each blood-crazy offspring (≥70) will be +" + ::Remilia.Config.HungerFrenzyChildPenalty + "。"
					});
				}
				ret.push({
					id = 101,
					type = "text",
					text = "Blood Pool: Currently available blood [color=#e63946]" + ::Remilia.getPool() + "[/color] / " + ::Remilia.getPoolMax()
				});
				ret.push({
					id = 102,
					type = "text",
					text = "Blood Tide: Cumulative wake-up value of this field [color=#e63946]" + ::Remilia.getLifetimeBlood() + "[/color]"
				});

				if (::Remilia.isRemiliaActor(actor))
				{
					local curPhase = ::Remilia.getPhase();
					local moonBonusText = "Initiative +" + ::Remilia.Config.YoungMoonInitiativeBonus;
					if (curPhase >= ::Remilia.Phase.Red)
					{
						moonBonusText = "Initiative +" + (::Remilia.Config.YoungMoonInitiativeBonus + ::Remilia.Config.RedMoonInitiativeBonus) + ", melee/range skills and melee/range defense +" + (::Remilia.Config.NewMoonStatBonus + ::Remilia.Config.RedMoonStatBonus) + ", the upper limit of action points is at least" + ::Remilia.Config.RedMoonActionPoints + ",RemiliaBlood ArtDamage +" + ::Remilia.pct(::Remilia.Config.RedMoonArtDamageMult) + "%";
					}
					else if (curPhase >= ::Remilia.Phase.New)
					{
						moonBonusText = "Initiative +" + ::Remilia.Config.YoungMoonInitiativeBonus + ", melee/range skills and melee/range defense +" + ::Remilia.Config.NewMoonStatBonus + ", the upper limit of action points is at least" + ::Remilia.Config.NewMoonActionPoints + ",RemiliaBlood ArtDamage +" + ::Remilia.pct(::Remilia.Config.NewMoonArtDamageMult) + "%";
					}
					ret.push({
						id = 108,
						type = "text",
						icon = "ui/icons/special.png",
						text = "Current moon phase: [color=#e63946]" + ::Remilia.getPhaseName(curPhase) + "[/color]"
					});
					ret.push({
						id = 109,
						type = "text",
						icon = "ui/icons/special.png",
						text = "Current moon phase bonus:" + moonBonusText
					});
					ret.push({
						id = 111,
						type = "text",
						icon = "ui/icons/special.png",
						text = "Blood Tide up to [color=#e63946]" + ::Remilia.Config.NewMoonThreshold + "[/color] enters New Moon, [color=#e63946]" + ::Remilia.Config.RedMoonThreshold + "[/color] enters Red Moon."
					});
				}
			}
		}
		catch (e)
		{
		}

		return ret;
	}
});
