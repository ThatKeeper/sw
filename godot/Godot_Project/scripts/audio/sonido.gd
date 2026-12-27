class_name Sonido
extends RefCounted
## SONIDO. Toca los archivos de assets/ por el cable que les toca, coloca cada ruido en su sitio y releva los bucles de la música.
## Equivale a js/audio.js, js/audio-campana.js, js/assets.js y js/ui/sonidos.js.
## Cables: Maestro <- Juego (compresor) <- Efectos (con el eco del lugar), Interfaz, Ambiente, Voces. La música va directa al Maestro.

static var ctx := false ## ya hay sonido
static var from = null ## enemigo que está actuando, para colocar sus ruidos
static var quiet := false
static var heat = 0.0
static var theme = null
static var menu = null
static var step := 0
static var vol = 0.7
static var musicVol = 0.5
static var out := "Efectos"
static var names: Array = []
static var temas := {}
static var _salas := {}

const AFINADOS := ["insert", "insertFine", "soul", "marca", "moneda", "learn", "mision", "descanso", "bell", "pista", "cofre"] ## son notas: no varían de tono
static var _tomas := {} ## efecto -> cuántas tomas tiene
static var _nodo: Node
static var _libres: Array = []
static var _libres2: Array = []
static var _suenan: Array = [] ## [altavoz, cuándo se corta]
static var _lugar := [1.0, 0.0, ""] ## ganancia, lado, cable
static var _anota = null ## partitura abierta: los ruidos y tonos se apuntan en vez de sonar
static var _st := {}

# ---- Montaje ----
static func _arranca() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/musica.json"))
	temas = d.temas
	_salas = d.salas
	Voces.FOE_VOX = d.gargantas
	Orquesta.THEMES = temas
	for c in ["efectos", "enemigos"]:
		for f in ResourceLoader.list_directory("res://assets/sonidos/" + c):
			if not f.ends_with(".mp3"): continue
			var n := f.get_basename()
			var i := n.rfind("-")
			if i > 0 and n.substr(i + 1).is_valid_int():
				var k: String = c + "/" + n.left(i)
				_tomas[k] = maxi(_tomas.get(k, 0), int(n.substr(i + 1)) + 1)
				n = n.left(i)
			if c == "efectos" and not n in names: names.append(n)

static func init():
	if ctx or _nodo: return
	ctx = true
	_nodo = Node2D.new()
	_nodo.name = "Sonido"
	_nodo.process_mode = Node.PROCESS_MODE_ALWAYS
	Principal.yo.add_child(_nodo)
	for k in 28:
		var a := AudioStreamPlayer.new()
		_nodo.add_child(a)
		_libres.append(a)
		var b := AudioStreamPlayer2D.new()
		b.attenuation = 0.0001
		b.max_distance = 1.0e6
		_nodo.add_child(b)
		_libres2.append(b)
	setVol(vol, musicVol)
	buses(_u, _a, _v)
	for k in _tomas: ResourceLoader.load_threaded_request("res://assets/sonidos/%s-0.mp3" % k)
	if _amb_quiere:
		var k := _amb_quiere
		_amb_quiere = ""
		ambience(k)

static var _u = 0.8
static var _a = 0.8
static var _v = 0.7
static func _pon(cable: String, v: float) -> void: AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(cable), maxf(0.0, v))
static func setVol(v, m):
	vol = v
	musicVol = m
	_pon("Efectos", v)
static func buses(u = null, a = null, v = null):
	if u != null: _u = u
	if a != null: _a = a
	if v != null: _v = v
	_pon("Interfaz", _u)
	_pon("Ambiente", _a)
	_pon("Voces", _v)

# ---- Altavoces ----
static func _toca(s: AudioStream, gan := 1.0, tono := 1.0, desde := 0.0, dura := 0.0) -> void:
	if s == null: return
	gan *= _lugar[0]
	if gan < 0.0008: return
	var lado: float = _lugar[1]
	var p = (_libres2 if lado else _libres).pop_back()
	if p == null: # todos ocupados: se releva el más antiguo de su clase
		for i in _suenan.size():
			if (_suenan[i][0] is AudioStreamPlayer2D) == (lado != 0.0):
				p = _suenan[i][0]
				_suenan.remove_at(i)
				break
	if p == null: return
	p.stream = s
	p.volume_linear = gan
	p.pitch_scale = maxf(0.05, tono)
	p.bus = out + _lugar[2] if out == "Efectos" else out
	if lado:
		var w := Vector2(_nodo.get_viewport_rect().size)
		p.position = Vector2(w.x * (0.5 + lado * 0.5), w.y * 0.5)
	p.play(desde)
	_suenan.append([p, Time.get_ticks_msec() + dura / tono * 1000.0 if dura else 0.0])

static func _archivo(k: String) -> AudioStream:
	if not _st.has(k):
		var r := "res://assets/sonidos/" + k + ".mp3"
		_st[k] = load(r) if ResourceLoader.exists(r) else null
	return _st[k]

# ---- Efectos ----
static func play(name, a = 0):
	name = str(name)
	if a == null: a = 0
	if Pistas.captions and Pistas.on.has(name): Pistas.caption(Pistas.on[name])
	if not ctx: return
	if name.begins_with("ui") or name == "crepita":
		var era := out
		out = "Interfaz" if name != "crepita" else "Ambiente"
		_efecto(name, a)
		out = era
		return
	if from != null and name != "hurt":
		var e = from
		from = null
		place(e.x, e.y, func(): _efecto(name, a))
		from = e
		return
	_efecto(name, a)
	if from == null: Orquesta.disparo(name)

static func _efecto(name: String, a) -> void:
	var k := "efectos/" + name
	var n: int = _tomas.get(k, 0)
	_toca(_archivo(k + ("-%d" % clampi(roundi(a), 0, n - 1) if n else "")), 1.0, 1.0 if name in AFINADOS else 0.95 + randf() * 0.1)

static func foe(kind, ev = null, _x = null):
	if not ctx: return
	var k := "enemigos/%s-%s" % [kind, ev]
	var n: int = _tomas.get(k, 0)
	if n: _toca(_archivo("%s-%d" % [k, randi() % n]), 1.0, 0.92 + randf() * 0.16)

const VOCAL := { "a": 0, "á": 0, "e": 1, "é": 1, "i": 2, "í": 2, "y": 2, "o": 3, "ó": 3, "u": 4, "ú": 4, "ü": 4 }
static func talk(id, letra = null, bend = 1):
	var v = VOCAL.get(str(letra).to_lower())
	if v == null: return false
	if ctx:
		var s := _archivo("voces/" + str(id))
		if s == null: s = _archivo("voces/nadie")
		var era := out
		out = "Voces"
		_toca(s, 1.0, bend if bend else 1.0, v * 0.25, 0.2)
		out = era
	return true

## Lo que suene dentro de fn, en el sitio x, y del mundo: volumen por distancia, reparto a los lados y sordo si está lejos o detrás de una pared
static func place(x, y = 0, fn = null, k = 1):
	if k == null: k = 1
	if Pistas.arrows: Pistas.ping(x, y)
	if not ctx: return
	var p = Juego.player
	var d := Vector2(x - p.x, y - p.y).length() if p else 0.0
	if d > 460: return
	var g: float = k * clampf(1.12 - d / 460.0, 0.12, 1.0)
	var cable := ""
	if p and Orquesta.eco:
		var muro: bool = d > 50 and Juego.camp and Mundo.room != null and not Mundo.sees(p.x, p.y - 16, x, y - 14)
		if muro:
			g *= 0.8
			cable = "Muro" if d < 230 else "MuroLejos"
		elif d >= 200: cable = "Lejos" if d < 340 else "MuyLejos"
	var era := _lugar
	_lugar = [era[0] * g, clampf((x - p.x) / 260.0, -0.8, 0.8) if p else 0.0, cable]
	if absf(_lugar[1]) < 0.02: _lugar[1] = 0.0
	fn.call()
	_lugar = era

# ---- Lo que se fabrica al momento ----
static func partitura(fn: Callable, cable := "", gan := 1.0) -> void:
	if not ctx: return
	var era = _anota
	_anota = []
	fn.call()
	var L: Array = _anota
	_anota = era
	if L.is_empty(): return
	var b := cable if cable else out
	var sitio := _lugar.duplicate()
	Sintesis.pide(L, func(s, g):
		var o := out
		var l := _lugar
		out = b
		_lugar = sitio
		_toca(s, g * gan)
		out = o
		_lugar = l)
static func _apunta(n: Array) -> void:
	if _anota != null: _anota.append(n)
	else: partitura(func(): _anota.append(n))
static func noise(dur, freq, gan, tipo = "lowpass", q = 0.7, to = null, at = 0, _b = null):
	if ctx: _apunta(["ruido", snappedf(dur, 0.001), snappedf(freq, 1), snappedf(gan, 0.002), tipo if tipo else "lowpass", q if q != null else 0.7, snappedf(to if to != null else freq, 1), snappedf(at if at else 0, 0.001)])
static func tone(freq, dur, gan, tipo = "square", to = null, at = 0, _b = null):
	if ctx: _apunta(["tono", snappedf(freq, 1), snappedf(dur, 0.001), snappedf(gan, 0.002), tipo if tipo else "square", snappedf(to if to != null else freq, 1), snappedf(at if at else 0, 0.001)])
static func swell(midi, dur, gan, tipo, off = 0, vib = 0):
	if ctx: _apunta(["nota", snappedf(midi, 0.01), snappedf(dur, 0.01), snappedf(gan, 0.002), tipo, snappedf(off, 0.001), vib])

# ---- Escena: tema y ambiente ----
static func scene(r = false): # sala, descripción {theme, amb}, null en los menús o nada en el modo Oleadas
	var B = null
	var th = null
	if r is Dictionary:
		B = r if r.get("raw") else MDataBiomas.BIOME.get(r.biome)
		th = B.get("theme") if r.get("raw") else _salas.get(r.id, B.get("theme"))
	elif r == null: th = menu
	if theme != th:
		theme = th
		step = 0
	ambience(str(B.get("amb", "")) if B and B.get("amb") else "")
	if B == null:
		Orquesta.entra(null)
		Orquesta.k = 1.0
	elif not r.get("raw"): Orquesta.entra(r)

static var _amb_quiere := ""
static var _amb_suena := ""
static var _ambs: Array = [] ## [altavoz, nivel, hasta]
static func ambience(k) -> void:
	if not ctx:
		_amb_quiere = k
		return
	if k == _amb_suena: return
	_amb_suena = k
	for a in _ambs: a[2] = 0.0
	if not Sintesis.AMBIENTES.has(k): return
	Sintesis.ambiente(k, func(s, g):
		if _amb_suena != k: return
		var p := AudioStreamPlayer.new()
		p.bus = "Ambiente"
		p.stream = s
		p.volume_linear = 0.0
		_nodo.add_child(p)
		p.play()
		_ambs.append([p, 0.0, g]))

## El tiempo que hace: un hilo de ruido de esa frecuencia, encima del ambiente del lugar. Se cruza con el anterior
static var _sis: Array = []
static var _sis_quiere := ""
static func siseo(f: int, gan: float) -> void:
	var k := "siseo%d" % f if f and gan > 0 else ""
	_sis_quiere = k
	for a in _sis: a[2] = a[4] * gan if a[3] == k else 0.0
	if k == "" or _sis.any(func(a): return a[3] == k): return
	Sintesis.ambiente(k, func(s, g):
		if _sis_quiere != k: return
		var p := AudioStreamPlayer.new()
		p.bus = "Ambiente"
		p.stream = s
		p.volume_linear = 0.0
		_nodo.add_child(p)
		p.play()
		_sis.append([p, 0.0, g * gan, k, g]))

# ---- Música: dos altavoces que se relevan justo donde acaba el bucle, y fundido al cambiar de tema o de calma a combate ----
static var deck = null
static var _viejos: Array = []
static func hush() -> void:
	if deck:
		_viejos.append(deck)
		deck = null
static func _tema() -> void:
	var M = temas.get(theme) if theme else null
	var key = null if quiet or not musicVol else (theme if theme else "oleadas") + ("-combate" if heat > 0.5 or (M and M.get("gallop")) else "-calma")
	if key and not Recursos.idx.musica.has(key): key = key.replace("-combate", "-calma")
	if key == null or not Recursos.idx.musica.has(key):
		hush()
		return
	if deck and deck.key == key: return
	hush()
	var m: Dictionary = Recursos.idx.musica[key]
	var s = load("res://assets/" + m.src)
	deck = { key = key, bucle = m.bucle, vol = 0.0, cur = 0, a = [] }
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Musica"
		p.stream = s
		p.volume_linear = 0.0
		_nodo.add_child(p)
		deck.a.append(p)
	deck.a[0].play()
static func donde(d) -> float: return d.a[d.cur].get_playback_position() + AudioServer.get_time_since_last_mix()

static func cuadro(dt: float) -> void:
	if not ctx: return
	var ya := Time.get_ticks_msec()
	for i in range(_suenan.size() - 1, -1, -1):
		var q: Array = _suenan[i]
		if q[1] and ya >= q[1]: q[0].stop()
		if not q[0].playing:
			q[0].stream = null
			(_libres2 if q[0] is AudioStreamPlayer2D else _libres).append(q[0])
			_suenan.remove_at(i)
	for L in [_ambs, _sis]:
		for i in range(L.size() - 1, -1, -1):
			var a: Array = L[i]
			a[1] += (a[2] - a[1]) * (1.0 - exp(-dt / (0.8 if a[2] else 0.4)))
			a[0].volume_linear = a[1]
			if not a[2] and a[1] < 0.0005:
				a[0].queue_free()
				L.remove_at(i)
	_tema()
	var v := minf(1.0, musicVol * 0.9 * Orquesta.k)
	if deck:
		deck.vol = minf(1.0, deck.vol + dt * 2.0)
		var p: AudioStreamPlayer = deck.a[deck.cur]
		for a in deck.a: a.volume_linear = deck.vol * v
		var de_mas: float = p.get_playback_position() - deck.bucle
		if de_mas >= 0.0 or not p.playing: # el relevo entra con lo que lleve de retraso, para no perder el compás
			deck.cur = 1 - deck.cur
			deck.a[deck.cur].play(clampf(de_mas, 0.0, 0.2))
	for i in range(_viejos.size() - 1, -1, -1):
		var o = _viejos[i]
		o.vol -= dt * 1.5
		for a in o.a: a.volume_linear = maxf(0.0, o.vol) * v
		if o.vol <= 0.0:
			for a in o.a: a.queue_free()
			_viejos.remove_at(i)

## En segundo plano, silencio
static func pausa(si: bool) -> void:
	AudioServer.set_bus_mute(0, si)
	if _nodo: _nodo.process_mode = Node.PROCESS_MODE_DISABLED if si else Node.PROCESS_MODE_ALWAYS
