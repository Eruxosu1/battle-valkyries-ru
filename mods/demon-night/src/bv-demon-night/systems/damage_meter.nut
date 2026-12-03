// Calibration tool: logs how much damage the company deals per round and which damage class it belongs to.
// Class "lethal" = Battle Valkyries managed skill or signature weapon; "ordinary" = everything else.
// Use it to tune demon HP and the per-round damage caps in docs/COMBAT_RULES.md.
::BVDemonNight.Meter <- {
	Round = -1,
	Data = null,
	function enabled() { return ::BVDemonNight.setting("DebugDamageMeter") == true; },
	function armorOf( _actor )
	{
		local total = 0;
		try { total += _actor.getArmor(::Const.BodyPart.Head); total += _actor.getArmor(::Const.BodyPart.Body); }
		catch (e) {}
		return total;
	},
	function flushBattle()
	{
		this.flush();
		this.Data = null;
		this.Round = -1;
	},
	Described = {},
	function describeOrdinary( _skill, _name )
	{
		if (_name in this.Described) return;
		this.Described[_name] <- true;
		local sid = "?", iid = "?", itype = "?";
		try { sid = _skill.getID(); } catch (e) {}
		try { local it = _skill.getItem(); if (it != null) { iid = it.getID(); itype = it.getItemType(); } } catch (e) {}
		::logInfo("[Demon Night][Meter] classify [o]: name=\"" + _name + "\" skillID=" + sid + " itemID=" + iid + " itemType=" + itype);
	},
	function fresh()
	{
		return { Lethal = 0.0, Ordinary = 0.0, ArmorLethal = 0.0, ArmorOrdinary = 0.0, Hits = 0, MaxHit = 0.0, MaxHitSkill = "", Skills = {} };
	},
	function flush()
	{
		if (this.Data == null || this.Data.Hits == 0) return;
		local d = this.Data;
		local lines = "";
		foreach (name, v in d.Skills) lines += name + "=" + ::Math.round(v) + " ";
		::logInfo("[Demon Night][Meter] round " + this.Round + ": HP lethal " + ::Math.round(d.Lethal) + ", HP ordinary " + ::Math.round(d.Ordinary)
			+ ", armor lethal " + ::Math.round(d.ArmorLethal) + ", armor ordinary " + ::Math.round(d.ArmorOrdinary)
			+ ", hits " + d.Hits + ", biggest hit " + ::Math.round(d.MaxHit) + " (" + d.MaxHitSkill + ") | by skill: " + lines);
	},
	function record( _target, _attacker, _skill, _hpDelta, _armorDelta )
	{
		if (_attacker == null || _target == null) return;
		try { if (_target.isAlliedWithPlayer() || !_attacker.isAlliedWithPlayer()) return; }
		catch (e) { return; }
		local round = 0;
		try { round = ::Time.getRound(); } catch (e) {}
		if (round != this.Round || this.Data == null)
		{
			this.flush();
			this.Data = this.fresh();
			this.Round = round;
		}
		local lethal = ::BVDemonNight.isDemonLethalSource(_skill);
		local name = "?";
		try { name = _skill != null ? _skill.getName() : "?"; } catch (e) {}
		name += lethal ? "[L]" : "[o]";
		if (!lethal) this.describeOrdinary(_skill, name);
		local d = this.Data;
		d.Hits += 1;
		if (lethal) { d.Lethal += _hpDelta; d.ArmorLethal += _armorDelta; }
		else { d.Ordinary += _hpDelta; d.ArmorOrdinary += _armorDelta; }
		local total = _hpDelta + _armorDelta;
		if (total > d.MaxHit) { d.MaxHit = total; d.MaxHitSkill = name; }
		d.Skills[name] <- (name in d.Skills ? d.Skills[name] : 0.0) + total;
	}
};
