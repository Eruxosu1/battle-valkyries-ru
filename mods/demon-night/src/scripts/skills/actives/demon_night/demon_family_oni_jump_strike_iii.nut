// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Удар с прыжка.
// New trajectory/zone: pattern pounce (stage I was pounce), 3 hits, reach 3. Numbers are placeholders until balance.
this.demon_family_oni_jump_strike_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.jump_strike_iii",
		Name = "Удар с прыжка (эволюционный)",
		Description = "Удар с прыжка, эволюционная форма (III уровень).",
		Pattern = "pounce",
		Hits = 3,
		Reach = 3,
		DmgMin = 19,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 3
	}
});
