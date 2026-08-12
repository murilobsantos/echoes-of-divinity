extends RefCounted

## Isola drivers visuais de estado persistente e telemetria humana. Capturas de
## QA abrem as mesmas cenas públicas, mas não são sessões de jogador e jamais
## podem substituir `latest-session.json` ou alterar o save usado no playtest.

static func isolate(tree: SceneTree) -> bool:
	var game_state := tree.root.get_node_or_null("GameState")
	if game_state != null:
		game_state.persistence_enabled = false
	var telemetry := tree.root.get_node_or_null("PlaytestTelemetry")
	if telemetry != null:
		telemetry.enabled = false
	if DisplayServer.get_name() == "headless":
		push_error("Drivers de captura exigem display e renderizador reais; remova --headless.")
		tree.quit(2)
		return false
	return true
