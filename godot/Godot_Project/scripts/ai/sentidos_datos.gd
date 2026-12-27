class_name MSentidos
extends RefCounted
## SENTIDOS. Lo que saben los enemigos y lo que hacen con ello: oyen, dudan, van a mirar, pierden el rastro, se cubren, rodean, tocan la alarma,
## se asustan y corren a contarlo. Los métodos de foes*.js siguen mandando en cada pelea; esto decide cuándo y desde dónde.
## Persona: cada clase, en números de 0 a 1. valor: se echa encima cuando recargas; cautela: busca parapeto; olfato: tiempo que sigue el rastro;
## equipo: avisa y toca la alarma; miedo: vida por debajo de la que huye si se queda solo; alto: le gusta disparar desde arriba; oido: alcance
# Procede de js/sentidos.js

static var PERSONA


static func _arranca():
	PERSONA = {
		raider = { valor = 0.6, cautela = 0, olfato = 0.4, equipo = 0.2, miedo = 0, alto = 0, oido = 0.9, rodea = 1 },
		gunner = { valor = 0.1, cautela = 0.4, olfato = 0.4, equipo = 0.3, miedo = 0, alto = 0.7, oido = 0.9 },
		brute = { valor = 0.3, cautela = 0, olfato = 0.7, equipo = 0, miedo = 0, alto = 0, oido = 0.6 },
		bandit = { valor = 0.5, cautela = 0.6, olfato = 0.5, equipo = 0.6, miedo = 0.35, alto = 0.4, oido = 1, esquiva = 0.3, rodea = 0.4 },
		pistolero = { valor = 0.9, cautela = 0.5, olfato = 0.8, equipo = 0.4, miedo = 0, alto = 0.6, oido = 1.2 },
		heavy = { valor = 0.7, cautela = 0, olfato = 0.5, equipo = 0.6, miedo = 0, alto = 0, oido = 0.8 },
		hunter = { valor = 0.3, cautela = 0.8, olfato = 1, equipo = 0.2, miedo = 0.25, alto = 0.9, oido = 1.4, esquiva = 0.2 },
		miner = { valor = 0.4, cautela = 0, olfato = 0.3, equipo = 0.3, miedo = 0, alto = 0, oido = 0.6 },
		experiment = { valor = 1, cautela = 0, olfato = 0.8, equipo = 0, miedo = 0, alto = 0, oido = 1.1, rodea = 0.7 },
		damned = { valor = 0.3, cautela = 0, olfato = 0.6, equipo = 0.1, miedo = 0, alto = 0, oido = 0.7 },
		guardian = { valor = 0.2, cautela = 0, olfato = 0.9, equipo = 0.5, miedo = 0, alto = 0, oido = 0.8 },
		sereno = { valor = 0.2, cautela = 0, olfato = 0.9, equipo = 0.9, miedo = 0, alto = 0, oido = 1.2 },
		coyote = { valor = 0.8, cautela = 0, olfato = 1, equipo = 0.7, miedo = 0.45, alto = 0, oido = 1.5 },
		recaudador = { valor = 0.6, cautela = 0.3, olfato = 0.7, equipo = 0.7, miedo = 0.4, alto = 0, oido = 1 },
		guarda = { valor = 0.6, cautela = 0.7, olfato = 0.7, equipo = 1, miedo = 0.3, alto = 0.6, oido = 1.1, esquiva = 0.25 },
		fogonero = { valor = 0.4, cautela = 0, olfato = 0.5, equipo = 0.6, miedo = 0, alto = 0, oido = 0.5 },
		escribiente = { valor = 0.1, cautela = 0.5, olfato = 0.4, equipo = 0.8, miedo = 0, alto = 0, oido = 1 },
	 }
	Sentidos._arranca()
	Habitos._arranca()
	Memoria._arranca()


