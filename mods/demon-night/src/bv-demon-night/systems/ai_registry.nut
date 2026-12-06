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

// Test builds: let the AI log which behaviour each unit picked (the behaviours already check Const.AI.VerboseMode).
if (::BVDemonNight.Config.DemonAIVerbose)
{
	try { ::Const.AI.VerboseMode = true; } catch (e) { ::logInfo("[Demon Night][AI] cannot enable AI verbose mode: " + e); }
}
