// On-screen Coven Blood counter for tactical combat.
//
// Battle Brothers' combat UI is HTML/jQuery. We patch the tactical top-bar options module's
// createDIV (the same injection point Legends uses for its combat UI) to append a small text
// readout to the screen, then poll the Squirrel side for the current pool value via SQ.call.
// The counter is appended to .root-screen (which persists across screens), so it must be torn
// down explicitly when the battle ends - we do that from the module's destroyDIV, the reliable
// per-battle teardown counterpart to createDIV. Everything is wrapped so that if anything goes
// wrong the counter simply doesn't appear - the base combat UI is untouched.
(function ()
{
	"use strict";

	if (typeof TacticalScreenTopbarOptionsModule === "undefined")
	{
		return;
	}

	var COUNTER_CLASS = "remilia-pool-counter";
	var REFRESH_MS = 400;

	// Width floor for the readout box, in rem.
	//
	// The div carries no width of its own, so in theory shrink-to-fit would size it to the text.
	// In practice the base combat stylesheet constrains it, and the tail of the string ("Blood Tide <n>")
	// rendered OUTSIDE the dark background box instead of widening it. Pinning a min-width stops
	// that: the box can still grow past this for long values, but it can never be squeezed
	// narrower than the worst-case string.
	//
	// History:
	//   26 -> 32  tail still clipped (2026-07-27)
	//   32 -> 24  overshot; the box was visibly much wider than the text (2026-07-28)
	//
	// The real bug behind the original clipping was NOT the width - it was that the separator
	// between "Blood Pool x / y" and "Blood Tide z" is two ordinary spaces, and HTML collapses runs of
	// whitespace to a single space (white-space:nowrap does not preserve them). The two halves
	// ran together as "1000Blood Tide 0". Fixed by switching to white-space:pre below, which both
	// preserves the spaces AND still suppresses wrapping.
	var COUNTER_MIN_WIDTH_REM = 24;

	// Remove the counter and stop its polling for a given module instance.
	function teardown(_module)
	{
		try
		{
			if (_module.mRemiliaTimer)
			{
				clearInterval(_module.mRemiliaTimer);
				_module.mRemiliaTimer = null;
			}
			if (_module.mRemiliaCounter)
			{
				_module.mRemiliaCounter.remove();
				_module.mRemiliaCounter = null;
			}
		}
		catch (e)
		{
		}
		// Belt-and-braces: drop any stray counter div left in the DOM.
		try { $("." + COUNTER_CLASS).remove(); } catch (e2) {}
	}

	var _originalCreateDIV = TacticalScreenTopbarOptionsModule.prototype.createDIV;

	TacticalScreenTopbarOptionsModule.prototype.createDIV = function (_parentDiv)
	{
		if (_originalCreateDIV)
		{
			_originalCreateDIV.call(this, _parentDiv);
		}

		var self = this;

		try
		{
			// Remove any stale counter (and timer) from a previous battle.
			teardown(self);

			var counter = $('<div class="' + COUNTER_CLASS + '"/>');
			counter.text("Blood Pool ... Blood Tide ...");
			counter.css({
				"position": "absolute",
				"left": "1.0rem",
				"bottom": "1.0rem",
				"z-index": "500",
				"padding": "0.4rem 0.9rem",
				"background": "rgba(20, 6, 8, 0.78)",
				"border": "1px solid rgba(140, 20, 24, 0.9)",
				"border-radius": "0.3rem",
				"color": "#e63946",
				"font-size": "1.6rem",
				"font-weight": "bold",
				"text-shadow": "0 0 0.3rem rgba(0,0,0,0.9)",
				"pointer-events": "none",
				// "pre" not "nowrap": both stop wrapping, but only "pre" preserves the run of
				// spaces that separates 血池 from 血潮. With "nowrap" they collapsed into one
				// and the readout rendered as "Blood Pool 0 / 1000Blood Tide 0".
				"white-space": "pre",
				// Keep the background box at least as wide as the worst-case string so the
				// trailing 血潮 value can never render outside it. box-sizing:border-box makes
				// min-width include the padding, so the number below is the whole box.
				"box-sizing": "border-box",
				"min-width": COUNTER_MIN_WIDTH_REM + "rem",
				"width": "auto",
				"max-width": "none",
				"overflow": "visible"
			});

			// Belt and braces: if the engine's Blink build supports intrinsic sizing, let the box
			// track its content exactly. Unsupported values are simply dropped by the CSS parser,
			// in which case the min-width above still does the job.
			try { counter.css("width", "max-content"); } catch (eW) {}

			$(".root-screen").append(counter);
			self.mRemiliaCounter = counter;

			var refresh = function ()
			{
				if (!self.mRemiliaCounter)
				{
					if (self.mRemiliaTimer)
					{
						clearInterval(self.mRemiliaTimer);
						self.mRemiliaTimer = null;
					}
					return;
				}

				if (self.mSQHandle)
				{
					SQ.call(self.mSQHandle, "remilia_getPoolText", null, function (_txt)
					{
						if (self.mRemiliaCounter && _txt)
						{
							self.mRemiliaCounter.text(_txt);
						}
					});
				}
			};

			refresh();
			self.mRemiliaTimer = setInterval(refresh, REFRESH_MS);
		}
		catch (e)
		{
		}
	};

	// When the tactical screen is torn down at the end of the battle, remove the counter so it
	// doesn't linger on the world map.
	var _originalDestroyDIV = TacticalScreenTopbarOptionsModule.prototype.destroyDIV;

	TacticalScreenTopbarOptionsModule.prototype.destroyDIV = function ()
	{
		teardown(this);

		if (_originalDestroyDIV)
		{
			return _originalDestroyDIV.apply(this, arguments);
		}
	};
})();

