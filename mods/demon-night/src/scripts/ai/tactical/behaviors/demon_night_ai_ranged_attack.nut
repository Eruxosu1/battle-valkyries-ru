this.demon_night_ai_ranged_attack <- this.inherit("scripts/ai/tactical/behavior", {
	m = {
		TargetTile = null,
		// Every ranged demon skill goes here (far shot now; the ranged families of TACTICS.md 13.1 later).
		PossibleSkills = [
			"bv_demon_night.active.far_shot"
		],
		LastLogRound = -1,
		SelectedSkill = null,
		MovePick = null
	},
	function create()
	{
		this.m.ID = this.Const.AI.Behavior.ID.AttackBow;
		this.m.Order = this.Const.AI.Behavior.Order.AttackBow;
		this.behavior.create();
	}

	// Movement lives in this evaluated behaviour: the engine never asks the separate movement behaviour
	// (no [Move] eval in the logs), but it does ask this one. Without a shot, a demon uses a movement skill.
	function onEvaluate( _entity )
	{
		this.m.MovePick = null;
		local shot = this.evaluateShot(_entity);
		if (shot != this.Const.AI.Behavior.Score.Zero) return shot;
		local mv = this.new("scripts/ai/tactical/behaviors/ai_demon_night_move");
		local mp = mv.pick(_entity);
		if (mp == null)
		{
			local r = ::Time.getRound();
			if (!("LastMoveNote" in _entity.m) || _entity.m.LastMoveNote != r)
			{
				_entity.m.rawset("LastMoveNote", r);
				::logInfo("[Demon Night][Move] none: " + _entity.getName() + " " + mv.diag(_entity));
			}
			return this.Const.AI.Behavior.Score.Zero;
		}
		this.m.MovePick = mp;
		return this.Const.AI.Behavior.Score.DemonNightMove;
	}

	function evaluateShot( _entity )
	{
		this.m.TargetTile = null;
		this.m.SelectedSkill = null;
		local score = this.getProperties().BehaviorMult[this.m.ID];

		if (_entity.getActionPoints() < this.Const.Movement.AutoEndTurnBelowAP)
		{
			return this.Const.AI.Behavior.Score.Zero;
		}

		if (_entity.getMoraleState() == this.Const.MoraleState.Fleeing)
		{
			return this.Const.AI.Behavior.Score.Zero;
		}

		if (!this.getAgent().hasVisibleOpponent())
		{
			return this.Const.AI.Behavior.Score.Zero;
		}

		local skills = [];

		foreach( skillID in this.m.PossibleSkills )
		{
			local skill = _entity.getSkills().getSkillByID(skillID);

			if (skill != null && skill.isUsable() && skill.isAffordable())
			{
				skills.push(skill);
			}
		}

		if (skills.len() == 0)
		{
			return this.Const.AI.Behavior.Score.Zero;
		}

		local targets = this.getAgent().getKnownOpponents();
		if (this.m.LastLogRound != ::Time.getRound())
		{
			this.m.LastLogRound = ::Time.getRound();
			::logInfo("[Demon Night][AI] ranged evaluate round=" + ::Time.getRound() + " user=" + _entity.getID() + " usableSkills=" + skills.len() + " knownOpponents=" + targets.len());
		}
		score = score * this.selectBestTargetAndSkill(_entity, targets, skills);

		if (this.m.TargetTile == null || this.m.SelectedSkill == null)
		{
			return this.Const.AI.Behavior.Score.Zero;
		}

		score = score * this.getFatigueScoreMult(this.m.SelectedSkill);

		return this.Const.AI.Behavior.Score.Attack * score;
	}

	function onBeforeExecute( _entity )
	{
	}

	function onExecute( _entity )
	{
		if (this.m.MovePick != null)
		{
			local mp = this.m.MovePick;
			this.m.MovePick = null;
			::logInfo("[Demon Night][Move] " + _entity.getName() + " uses " + mp.Skill.getName() + " -> " + mp.Tile.Coords.X + "," + mp.Tile.Coords.Y);
			mp.Skill.onUse(_entity, mp.Tile);
			return true;
		}
		if (this.m.IsFirstExecuted)
		{
			// The vanilla ranged behaviour reveals a hidden shooter when it fires at the player. Demons keep to the dark
			// (TACTICS.md: the company finds the shooter by the shot direction), so this is off unless DemonRevealOnShot.
			if (::BVDemonNight.Config.DemonRevealOnShot && this.m.TargetTile.getEntity().isPlayerControlled() && _entity.isHiddenToPlayer())
			{
				_entity.setDiscovered(true);
				_entity.getTile().addVisibilityForFaction(this.Const.Faction.Player);
			}

			this.getAgent().adjustCameraToTarget(this.m.TargetTile, this.m.SelectedSkill.getDelay());
			this.m.IsFirstExecuted = false;
			return false;
		}

		if (this.m.TargetTile != null && this.m.TargetTile.IsOccupiedByActor)
		{
			if (this.Const.AI.VerboseMode)
			{
				this.logInfo("* " + _entity.getName() + ": Using " + this.m.SelectedSkill.getName() + " against " + this.m.TargetTile.getEntity().getName() + "!");
			}

			::logInfo("[Demon Night][AI] ranged execute user=" + _entity.getID() + " skill=" + this.m.SelectedSkill.getID());
			this.m.SelectedSkill.use(this.m.TargetTile);

			if (_entity.isAlive() && (!_entity.isHiddenToPlayer() || this.m.TargetTile.IsVisibleForPlayer))
			{
				this.getAgent().declareAction();
				this.getAgent().declareEvaluationDelay(this.m.SelectedSkill.getDelay() + 750);
			}

			this.m.TargetTile = null;
			this.m.SelectedSkill = null;
		}

		return true;
	}

	function selectBestTargetAndSkill( _entity, _targets, _skills )
	{
		local bestSkills;
		local bestTarget;
		local bestChance = 0;
		local bestScore = -9000.0;
		local bestOpponentsAdjacent = 0;
		local myTile = _entity.getTile();
		local minChance = ::BVDemonNight.Config.DemonRangedMinChance;

		// Pass 1: every target this demon could shoot, with the real hit chance (skill.getHitchance) and distance.
		local cands = [];
		foreach( target in _targets )
		{
			if (target.Actor.isNull()) continue;
			local targetTile = target.Actor.getTile();
			if (!targetTile.IsVisibleForEntity) continue;
			local skills = [];
			foreach( s in _skills )
			{
				if (s.isInRange(targetTile) && s.onVerifyTarget(_entity.getTile(), targetTile))
				{
					skills.push({ Skill = s, Score = 0.0 });
				}
			}
			if (skills.len() == 0) continue;
			local chance = 50;
			try { chance = skills[0].Skill.getHitchance(target.Actor); } catch (e) { chance = 50; }
			cands.push({ Target = target, Skills = skills, Tile = targetTile, Chance = chance, Dist = myTile.getDistanceTo(targetTile) });
		}

		// Desperate: the only target left, or a target right next to the demon while every other one is far away.
		// Only then does a demon shoot at a target below DemonRangedMinChance.
		local desperate = false;
		if (cands.len() == 1)
		{
			desperate = true;
		}
		else if (cands.len() > 1)
		{
			local nearest = 999;
			local farthestOther = 0;
			foreach( c in cands )
			{
				if (c.Dist < nearest) nearest = c.Dist;
			}
			foreach( c in cands )
			{
				if (c.Dist > nearest) farthestOther = this.Math.max(farthestOther, c.Dist);
			}
			desperate = nearest <= 2 && farthestOther > 6;
		}

		// Pass 2: score the candidates by value x hit chance.
		foreach( c in cands )
		{
			local target = c.Target;
			local targetTile = c.Tile;
			local skills = c.Skills;
			if (c.Chance < minChance && !desperate) continue;

			local alliesAdjacent = 0;
			local opponentsAdjacent = 0;
			local score = 0.0;

			foreach( s in skills )
			{
				s.Score = this.queryTargetValue(_entity, target.Actor, s.Skill);
				score = score + s.Score;
			}

			if (myTile.getDistanceTo(targetTile) > 1)
			{
				for( local i = 0; i < this.Const.Direction.COUNT; i = ++i )
				{
					if (targetTile.hasNextTile(i))
					{
						local tile = targetTile.getNextTile(i);
						if (tile.IsEmpty)
						{
						}
						else if (tile.IsOccupiedByActor)
						{
							if (tile.getEntity().isAlliedWith(_entity))
							{
								score = score + 1.0 / 2.0 * this.queryTargetValue(_entity, tile.getEntity(), null);
								alliesAdjacent = ++alliesAdjacent;
							}
							else
							{
								score = score + 1.0 / 1.0 * this.queryTargetValue(_entity, tile.getEntity(), null);
								opponentsAdjacent = ++opponentsAdjacent;
							}
						}
					}
				}
			}

			if (targetTile.getZoneOfControlCount(_entity.getFaction()) < this.Const.AI.Behavior.RangedEngageIgnoreDangerMinZones)
			{
				score = score * (1.0 + (1.0 - this.Math.minf(1.0, this.queryActorTurnsNearTarget(target.Actor, myTile, _entity).Turns)) * this.Const.AI.Behavior.AttackDangerMult);
			}

			// Value x real hit chance: a target the demon barely hits is worth little, whatever its value.
			score = score * this.Math.maxf(0.05, c.Chance / 100.0);

			if (score > bestScore && (this.getProperties().TargetPriorityHittingAlliesMult >= 1.0 || alliesAdjacent <= this.Const.AI.Behavior.AttackRangedMaxAlliesAdjacent))
			{
				bestTarget = target;
				bestScore = score;
				bestSkills = skills;
				bestOpponentsAdjacent = opponentsAdjacent;
				bestChance = c.Chance;
			}
		}

		if (bestTarget != null)
		{
			::logInfo("[Demon Night][AI] ranged pick target=" + bestTarget.Actor.getName() + " chance=" + bestChance + " desperate=" + desperate);
			this.m.TargetTile = bestTarget.Actor.getTile();
			local chance = 0;
			local highestScore = 0;

			for( local i = 0; i < bestSkills.len(); i = ++i )
			{
				if (bestSkills[i].Score > highestScore)
				{
					highestScore = this.Math.floor(this.Math.pow(bestSkills[i].Score * 100, this.Const.AI.Behavior.AttackRangedChancePOW));
				}
			}

			for( local i = 0; i < bestSkills.len(); i = ++i )
			{
				local score = this.Math.floor(this.Math.pow(bestSkills[i].Score * 100, this.Const.AI.Behavior.AttackRangedChancePOW));

				if (score < highestScore * this.Const.AI.Behavior.AttackRangedScoreCutoff)
				{
				}
				else
				{
					chance = chance + score;
				}
			}

			if (chance != 0)
			{
				local pick = this.Math.rand(1, chance);

				for( local i = 0; i < bestSkills.len(); i = ++i )
				{
					local score = this.Math.floor(this.Math.pow(bestSkills[i].Score * 100, this.Const.AI.Behavior.AttackRangedChancePOW));

					if (score < highestScore * this.Const.AI.Behavior.AttackRangedScoreCutoff)
					{
					}
					else
					{
						if (pick <= score)
						{
							this.m.SelectedSkill = bestSkills[i].Skill;
							return this.Math.maxf(0.1, bestSkills[i].Score + this.Math.maxf(0.0, bestScore));
						}

						pick = pick - score;
					}
				}
			}
		}

		return 0.0;
	}

});
