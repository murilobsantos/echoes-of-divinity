extends Node2D

## Composição provisória, deliberadamente sem colisão. Ela define leitura de
## escala e luz da Câmara enquanto os assets finais passam pela curadoria.
## O Vaso cruza o primeiro plano; a estátua e correntes vivem no plano médio.

func _ready() -> void:
	# O fundo base ocupa z=0. A composição precisa ficar acima dele, mas abaixo do
	# mundo físico; o valor anterior (-3) a escondia quase por completo.
	z_index = -4
	queue_redraw()

func _draw() -> void:
	# Feixe que conduz da ruína até o altar, sem competir com o ciano da interação.
	draw_colored_polygon(PackedVector2Array([
		Vector2(395, 30), Vector2(520, 30), Vector2(605, 300), Vector2(430, 300),
	]), Color(0.14, 0.48, 0.63, 0.075))
	# Fachada quebrada: massas largas, não blocos de editor repetidos.
	for column in [Vector2(80, 112), Vector2(206, 82), Vector2(854, 76), Vector2(1015, 106)]:
		_draw_ruined_column(column)
	# A estátua sem rosto segura uma coroa partida: narrativa ambiental, não texto.
	_draw_headless_colossus(Vector2(792, 230))
	_draw_chain(Vector2(658, 34), Vector2(742, 188))
	_draw_chain(Vector2(926, 28), Vector2(866, 184))
	# Fragmentos de mármore no plano médio dão profundidade perto do altar.
	for shard in [Rect2(388, 282, 23, 8), Rect2(572, 291, 35, 6), Rect2(690, 300, 20, 5)]:
		draw_rect(shard, Color(0.11, 0.12, 0.2, 0.88))

func _draw_ruined_column(origin: Vector2) -> void:
	var body := Rect2(origin.x, origin.y, 28, 176)
	draw_rect(body, Color(0.055, 0.065, 0.14, 0.94))
	draw_rect(Rect2(origin.x - 8, origin.y, 44, 13), Color(0.09, 0.09, 0.19, 0.96))
	draw_rect(Rect2(origin.x - 5, origin.y + 163, 38, 15), Color(0.075, 0.075, 0.16, 0.96))
	draw_line(Vector2(origin.x + 8, origin.y + 16), Vector2(origin.x + 8, origin.y + 158), Color(0.2, 0.16, 0.33, 0.56), 2.0)

func _draw_headless_colossus(origin: Vector2) -> void:
	# Corpo e ombros sugerem uma escala maior que o jogador; o espaço do rosto
	# fica intencionalmente vazio.
	draw_circle(origin + Vector2(0, -76), 54, Color(0.055, 0.06, 0.13, 0.92))
	draw_rect(Rect2(origin.x - 67, origin.y - 50, 134, 108), Color(0.052, 0.057, 0.12, 0.94))
	draw_rect(Rect2(origin.x - 34, origin.y - 142, 68, 46), Color(0.025, 0.028, 0.065, 0.98))
	# Coroa quebrada, lida em ouro apagado somente no plano médio.
	for spike in [Vector2(-54, -151), Vector2(-27, -170), Vector2(0, -159), Vector2(31, -176), Vector2(56, -148)]:
		draw_line(origin + spike + Vector2(0, 24), origin + spike, Color(0.55, 0.38, 0.18, 0.72), 3.0)
	draw_arc(origin + Vector2(0, -130), 62, 3.45, 6.0, 18, Color(0.47, 0.32, 0.16, 0.58), 3.0)

func _draw_chain(from: Vector2, to: Vector2) -> void:
	var steps := 11
	for index in range(steps):
		var a := from.lerp(to, float(index) / steps)
		var b := from.lerp(to, float(index + 1) / steps)
		var offset := Vector2(5.0 if index % 2 == 0 else -5.0, 0.0)
		draw_line(a + offset, b - offset, Color(0.19, 0.16, 0.3, 0.78), 2.0)
