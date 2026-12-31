extends Node
# Teste do jogo salvo: arquivo cortado, vazio, estragado, cópia de segurança e jogos presos por fechar na recompensa.
var falhas := 0

func _ok(nome: String, certo: bool) -> void:
	print(("ok    " if certo else "FALHA ") + nome)
	if not certo:
		falhas += 1

func _grava(arq: String, txt: String) -> void:
	var f := FileAccess.open(arq, FileAccess.WRITE)
	f.store_string(txt)
	f.close()

func _limpa() -> void:
	for a in [Game.SAVE_PATH, Game.SAVE_PATH + ".bak"]:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(a))

func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var S: String = Game.SAVE_PATH
	_limpa()
	_ok("sem arquivo: não mostra CONTINUAR", not Game.has_save())
	Game.new_game()
	Game.data["etapa"] = "vila"
	Game.data["vencidos"] = ["baku"]
	Game.data["poderes"] = ["furia"]
	Game.data["itens"] = ["fio"]
	Game.save()
	var bom := FileAccess.get_file_as_string(S)
	Game.new_game()
	_ok("grava e lê de volta", Game.load_save() and Game.data["itens"] == ["fio"] and Game.data["etapa"] == "vila")
	for caso in [["cortado ao meio", bom.substr(0, bom.length() / 2)], ["vazio", ""], ["lixo", "@@@###"], ["de outro formato", "[1,2,3]"], ["sem os campos", "{}"]]:
		_grava(S, caso[1])
		Game.new_game()
		_ok("arquivo %s: recupera pela cópia" % caso[0], Game.has_save() and Game.load_save() and Game.data["poderes"] == ["furia"])
	_grava(S + ".bak", "")
	_grava(S, "")
	_ok("os dois estragados: não mostra CONTINUAR", not Game.has_save())
	_grava(S, bom)
	_limpa_bak()
	_ok("jogo salvo antigo, sem cópia: abre normal", Game.has_save() and Game.load_save())
	# jogo antigo preso: 4 demônios vencidos, recompensa do 4º perdida, tudo selado no Refúgio
	var d: Dictionary = JSON.parse_string(bom)
	d["vencidos"] = ["baku", "xui", "wu", "kairen"]
	d["poderes"] = ["furia", "jade", "carmesim", "vazio"]
	_grava(S, JSON.stringify(d))
	Game.new_game()
	Game.load_save()
	_ok("jogo antigo preso: volta à recompensa que faltou", Game.data["etapa"] == "reward_kairen")
	# final bom: Ren abriu mão dos poderes; não pode voltar para recompensa nenhuma
	d["poderes"] = []
	d["vistos"] = ["shin_vencido"]
	_grava(S, JSON.stringify(d))
	Game.new_game()
	Game.load_save()
	_ok("depois do final bom: não inventa recompensa", Game.data["etapa"] == "vila")
	_limpa()
	print("RESULTADO ", "PASSOU" if falhas == 0 else "FALHOU")
	get_tree().quit(0 if falhas == 0 else 1)

func _limpa_bak() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH + ".bak"))
