// Demon Night: AI registry. Agent IDs are strings in this game (Legends: ::Const.AI.Agent.ID.LegendDemonAlp <- "agent.legend_demonalp").
// Demons are their own faction of units, not zombies, so they get their own agent ID.
if (!("DemonNight" in ::Const.AI.Agent.ID)) ::Const.AI.Agent.ID.DemonNight <- "agent.bv_demon_night";

// Movement behaviour (stage 3): its own behaviour ID, order and score.
if (!("DemonNightMove" in ::Const.AI.Behavior.ID))
{
	::Const.AI.Behavior.ID.DemonNightMove <- ::Const.AI.Behavior.ID.COUNT;
	::Const.AI.Behavior.ID.COUNT = ::Const.AI.Behavior.ID.COUNT + 1;
}
::Const.AI.Behavior.Order.DemonNightMove <- 2;
::Const.AI.Behavior.Score.DemonNightMove <- 2000;

// The engine looks the new ID up in its per-ID tables (behavior.getName(): "the index '96' does not exist" stopped
// every decision of the demons, so they stood still). Give the new ID an entry in each table that is indexed by ID.
try
{
	local B = ::Const.AI.Behavior;
	local nid = B.ID.DemonNightMove;
	if (typeof B.Name == "array")
	{
		while (B.Name.len() <= nid) B.Name.push("");
		B.Name[nid] = "DemonNightMove";
	}
	else
	{
		B.Name.rawset(nid, "DemonNightMove");
	}
	if (("BehaviorMult" in B) && typeof B.BehaviorMult == "array")
	{
		while (B.BehaviorMult.len() <= nid) B.BehaviorMult.push(1.0);
	}
	::logInfo("[Demon Night][AI] behaviour ID " + nid + " registered in Name" + (("BehaviorMult" in B) ? "/BehaviorMult" : ""));
}
catch (e)
{
	::logWarning("[Demon Night][AI] could not register the movement behaviour name: " + e);
}

// Test builds: let the AI log which behaviour each unit picked (the behaviours already check Const.AI.VerboseMode).
if (::BVDemonNight.Config.DemonAIVerbose)
{
	try { ::Const.AI.VerboseMode = true; } catch (e) { ::logInfo("[Demon Night][AI] cannot enable AI verbose mode: " + e); }
}
