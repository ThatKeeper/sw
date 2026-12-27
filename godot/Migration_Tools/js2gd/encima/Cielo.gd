static func rain(on = null, k = 1):
	# un hilo de ruido filtrado que sube y baja con el tiempo que haga
	if not Sonido.ctx: return
	if k == null: k = 1
	if hissW == on and absf((hissK if hissK else 1) - k) < 0.12: return
	Cielo.hissW = on
	Cielo.hissK = k
	Sonido.siseo({ "lluvia": 1900, "polvareda": 520, "tormenta": 380, "niebla": 240 }.get(on, 0), { "lluvia": 0.05, "polvareda": 0.06, "tormenta": 0.05, "niebla": 0.02 }.get(on, 0.0) * k)
