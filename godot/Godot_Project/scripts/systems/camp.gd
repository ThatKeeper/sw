class_name MCampaignCamp
extends RefCounted
## LA CAMPAÑA: estado persistente, paso de una sala a otra, interacciones, emboscadas, jefes y peligros.
## Todo lo que el mundo recuerda son banderas (S.flags): las condiciones de salas, misiones y diálogos son expresiones sobre ellas.
## 'a&!b|c'  y, o, no        '#q_nombre>=6'  cuenta banderas con ese prefijo
# Procede de js/campaign/camp.js

static var ZONES
static var PROMPTS


static func _arranca():
	ZONES = {
		polvo = "Polvo de Sangre", entranas = "Las Entrañas", consagrada = "Tierra Consagrada", linea = "La Línea Muerta", direccion = "Dirección General",
		linde = "La Linde Roja", desague = "El Desagüe",
	 }
	PROMPTS = {
		"npc": "Hablar", "door": "Entrar", "rest": "Descansar", "chest": "Abrir", "item": "Tomar", "doc": "Leer", "lever": "Accionar", "lock": "Abrir",
		"sign": "Leer", "tombs": "Mirar", "eyewall": "Mirar", "juegos": "Jugar",
	}
	Campana._arranca()


