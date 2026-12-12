// Clan aura: a soft red/orange/... haze behind the demon's body (one aura per clan, family colour inside the art).
// Carrier: the vanilla "background" sprite of the zombie body, which is the first (lowest) layer, so the aura sits
// behind the bust. Strength by stage: alpha 25/35/45%, scale 1.0/1.1/1.2 (TZ). Static: no animation.
// Unverified in game: that the background layer can take a brush and is free of other art (test it).
::BVDemonNight.Auras <- {
	Alpha = [ 0.25, 0.35, 0.45 ],
	Scale = [ 0.55, 0.6, 0.65 ],
	Lift = [ 22, 26, 30 ]
};

::BVDemonNight.Auras.apply <- function ( _actor )
{
	try
	{
		local p = _actor.m.rawin("Profile") ? _actor.m.Profile : null;
		if (p == null || p.Clan == null) return;
		local key = p.Clan;
		if (!::BVDemonNight.AuraAssets.Clan.rawin(key)) return;
		local a = ::BVDemonNight.AuraAssets.Clan[key];
		local lv = p.Stage == "III" ? 2 : (p.Stage == "II" ? 1 : 0);
		local bg = _actor.getSprite("background");
		bg.setBrush(a.Sprite);
		bg.Alpha = (this.Alpha[lv] * 255).tointeger();
		bg.Scale = this.Scale[lv];
		// Lift the aura up to the torso (the background layer sits at ground level, so it looked sunk into the floor).
		try { bg.Offset.Y = this.Lift[lv]; } catch (e) {}
		bg.Visible = true;
		::logInfo("[Demon Night][Aura] clan " + key + " stage " + p.Stage + " -> " + a.Sprite);
	}
	catch (e) { ::logInfo("[Demon Night][Aura] skipped: " + e); }
};
