class_name Enemigo
extends EnemigoBossSeis
## LOS JEFES BRAVOS. La versión que pelea en el Panteón y en Otra vuelta: avisan menos, descansan menos, saben cosas nuevas
## y, cuando les queda poco, dejan de guardarse nada. Se enciende con e.plus; sin ella nada de esto se nota.
# «Enemy» en js/bravos.js



func cuervo(dt = null, p = null, dx = null, dy = null, ad = null):
	return Bravo.own(self, "cuervoSuyo", dt, p, dx, dy, ad) if plus else self.cuervoSuyo(dt, p, dx, dy, ad)

func horror(dt = null, p = null, dx = null, dy = null, ad = null):
	return Bravo.own(self, "horrorSuyo", dt, p, dx, dy, ad) if plus else self.horrorSuyo(dt, p, dx, dy, ad)

func custodio(dt = null, p = null, dx = null, dy = null, ad = null):
	return Bravo.own(self, "custodioSuyo", dt, p, dx, dy, ad) if plus else self.custodioSuyo(dt, p, dx, dy, ad)

func ventura(dt = null, p = null, dx = null, dy = null, ad = null):
	return Bravo.own(self, "venturaSuyo", dt, p, dx, dy, ad) if plus else self.venturaSuyo(dt, p, dx, dy, ad)

