// Demon Night sprites (TZ 8): a demon is drawn as the portrait bust of its profile. Brushes are packed by
// tools/pack_demon_sprites.py; config/demon_sprites.nut lists the ones that exist. Nothing is assumed: a demon whose
// sprite is not in the manifest keeps the zombie knight art. Only sprite calls already used in this mod and in
// vanilla (getSprite, setBrush, Visible, Scale, Offset) are made, every one inside try/catch.
::BVDemonNight.Sprites <- {
	// Layers of the zombie knight that would be drawn on top of or beside a portrait bust.
	Hide = [ "head", "hair", "beard", "beard_top", "injury", "injury_body", "armor", "armor_upgrade_front", "armor_upgrade_back", "helmet", "helmet_damage", "body_blood", "accessory", "accessory_special", "surcoat", "tattoo_body", "tattoo_head", "shaft", "quiver", "miniboss" ]
	// The stand (socket: the Valkyries-style round base) is NOT hidden, so the demon sits on it like a figure on a base.,

	function keyOf( _p, _stage )
	{
		if (_p.Clan == null) return "wild." + _p.Family;
		return "clan." + _p.Clan + "." + _stage;
	},

	// The best available sprite name for a profile: its own stage, lower stages, then the wild sprite of the family.
	function resolve( _p )
	{
		local m = ::BVDemonNight.SpriteManifest.Sprites;
		local order = _p.Stage == "III" ? [ "III", "II", "I" ] : (_p.Stage == "II" ? [ "II", "I" ] : [ "I" ]);
		if (_p.Clan != null)
		{
			foreach (st in order)
			{
				local k = this.keyOf(_p, st);
				if (k in m) return m[k];
			}
		}
		local w = "wild." + _p.Family;
		if (w in m) return m[w];
		return null;
	},

	function apply( _actor )
	{
		if (!::BVDemonNight.Config.UseDemonSprites) return;
		local p = _actor.m.Profile;
		if (p == null) return;
		local name = this.resolve(p);
		if (name == null)
		{
			::logInfo("[Demon Night][Sprite] none for " + this.keyOf(p, p.Stage) + ": zombie art kept");
			return;
		}
		try
		{
			local body = _actor.getSprite("body");
			body.setBrush(name);
			body.Visible = true;
			// Facing: the bust is drawn toward the side set in the config (vanilla zombie bodies are flipped; demons were facing the wrong way).
			try { body.setHorizontalFlipping(::BVDemonNight.Config.DemonSpriteFlip); } catch (e) {}
			try { body.Scale = ::BVDemonNight.Config.DemonSpriteScale; } catch (e) {}
			try { body.Offset.Y = ::BVDemonNight.Config.DemonSpriteOffsetY; } catch (e) {}
			foreach (n in this.Hide)
			{
				try { _actor.getSprite(n).Visible = false; } catch (e) {}
			}
			_actor.m.rawset("DemonSpriteSet", true);
			_actor.setDirty(true);
			::logInfo("[Demon Night][Sprite] " + _actor.getName() + " -> " + name);
		}
		catch (e)
		{
			::logWarning("[Demon Night][Sprite] could not set " + name + ": " + e);
		}
	}
};
