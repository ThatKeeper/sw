class_name EnemigoBossSeis
extends EnemigoFoesLinea
## LOS DIEZ JEFES DE LA LEALTAD. Comparten un repertorio (Moves) y cada uno tiene su partitura (SCORE): qué sabe hacer en cada
## fase, a qué distancia y cuánto se queda descubierto después. El Falsario usa el repertorio de los demás: por eso está escrito así.
## might: cuánto más duelen los golpes mientras dura su pelea (lo aplica Player.hurt)
# «Enemy» en js/boss-seis.js



func ruelas(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func luna(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func prieto(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func grillo(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func rosaura(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func jonas(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func maquinista(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func sujeto(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func falsario(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

func traidor(dt = null, p = null, dx = null, dy = null, ad = null):
	return Seis.think(self, dt, p, dx, dy, ad)

