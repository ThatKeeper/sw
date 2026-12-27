class_name MPortada
extends RefCounted
## PORTADA. El pistolero espera junto a la zanja, el humo cruza por delante y un cartel clavado en un poste cuenta lo que se va a elegir.
# Procede de js/portada.js



static func _arranca():
	Portada._arranca()
	Acts._arranca()
	_paso_11595()
	_paso_11631()
	_paso_11671()
	_paso_11761()
	_paso_11810()
	_paso_11855()
	_paso_11897()
	_paso_12043()
	_paso_12162()
	# los navegadores no dejan sonar nada hasta el primer clic
	Dom.id("title").addEventListener("pointerdown", func(): return Sonido.init())


static func _paso_11595():
	var _o = Dom.id("go")
	_o.onclick = func(): return Portada.go()

static func _paso_11631():
	var _o = Dom.id("new")
	_o.onclick = func(): return Portada.fresh()

static func _paso_11671():
	var _o = Dom.id("pauseOpts")
	_o.onclick = _f
	var _o2 = Dom.id("openOpts")
	_o2.onclick = Dom.id("pauseOpts").onclick

static func _paso_11761():
	var _o = Dom.id("optsBack")
	_o.onclick = func(): return Portada.opts(false)

static func _paso_11810():
	var _o = Dom.id("optsReset")
	_o.onclick = func(): return Opciones.reset()

static func _paso_11855():
	var _o = Dom.id("leave")
	_o.onclick = func(): return Portada.leave()

static func _paso_11897():
	for b in Dom.querySelectorAll("#title [data-go]"):
		var _f = func():
			Sonido.init()
			Sonido.play("uiHoja")
			Portada.show(b.dataset.get("go"))
		b.onclick = _f

static func _paso_12043():
	for b in Dom.querySelectorAll("#title .back"):
		b.onclick = _f_2

static func _paso_12162():
	for b in Dom.querySelectorAll("#title .menu button"):
		var _f = func():
			if JS.eq(Portada.view, "inicio"):
				Poster.pon("go" if b.id == "go" else "nueva" if b.id == "new" else "opts" if b.id == "openOpts" else b.dataset.get("go"))
		b.addEventListener("focus", _f)

static func _f():
	Sonido.init()
	Portada.opts(true)

static func _f_2():
	Sonido.play("uiAtras")
	Portada.show()

