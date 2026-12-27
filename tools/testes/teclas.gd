extends Node
# Teste: toca uma partitura de teclas. --teclas "E:40-44,SPACE:60-70,..." (quadros de física a partir do início da fase)
# --diario ARQ grava posição/estado do Ren e do Luke por quadro. Uso com --diretor tools/testes/teclas.gd
var n := 0
var ev: Array = []
var log_f: FileAccess
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	for t in a[a.find("--teclas") + 1].split(","):
		var p := t.split(":")
		var q := p[1].split("-")
		ev.append([OS.find_keycode_from_string(p[0]), int(q[0]), int(q[1])])
	if a.has("--diario"):
		log_f = FileAccess.open(a[a.find("--diario") + 1], FileAccess.WRITE)
func _physics_process(_dt: float) -> void:
	var lv = Game.current
	if lv == null or lv.get("player") == null:
		return
	n += 1
	for e in ev:
		if n == e[1] or n == e[2]:
			var k := InputEventKey.new()
			k.keycode = e[0]
			k.physical_keycode = e[0]
			k.pressed = n == e[1]
			Input.parse_input_event(k)
	if log_f:
		var p = lv.player
		log_f.store_line("%d %.0f %.0f %s %s | luke %s | hp %d" % [n, p.global_position.x, p.global_position.y, p.state, p.spr.animation, str(lv.luke.global_position.round()) if lv.luke else "-", p.hp])
