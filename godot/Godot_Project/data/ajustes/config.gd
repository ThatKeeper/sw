class_name MConfig
extends RefCounted
## Todos los valores de "sensación" están aquí para poder ajustarlos sin tocar la lógica.
## Distancias en píxeles del juego, tiempos en segundos.
# Procede de js/config.js

static var CFG
# ARSENAL. Cada arma tiene su propia clase (revolver.js, weapons.js); aquí solo viven sus números.
static var WEAPON
# teclas 1 a 4 y sectores del menú radial
static var WEAPON_ORDER


static func _arranca():
	CFG = {
		gravity = 980, maxFall = 460,
		player = {
			w = 10, h = 25, hp = 100, run = 168, accel = 1700, airAccel = 1150, friction = 1500, overspeedDecay = 330, jump = 372, jumpCut = 0.45, coyote = 0.1,
			jumpBuffer = 0.13, dashSpeed = 400, dashTime = 0.15, dashKeep = 0.55, dashInv = 0.2, dashCharges = 1, dashMax = 2, dashRegen = 0.85, dashGround = 1.4,
			dashAir = 0.6, hurtInv = 0.75, airRecoil = 78, dashBuffer = 0.12,
		 },
		moves = {
			flow = 34, wave = 62, waveJump = 0.68, refund = 0.35, cap = 540, show = 300, grace = 0.12, late = 0.07, window = 0.13, airDrag = 130, landDrag = 640,
			slide = 235, slideDrag = 230, grip = 62, gripSlip = 230, gripTime = 1.5, apoyo = 205, apoyoIn = 95, apoyoUp = 292, hardFall = 176, hardTime = 0.2,
			buffer = 0.16, wall = 13, kick = 235, kickUp = 312, fade = [1, 0.7, 0.4, 0], diveAt = 45, diveV = 660, diveMax = 900, nudge = 5, step = 7,
		 },
		gun = {
			latchMin = 0.04, swing = 0.09, eject = 0.11, fireDelay = 0.19, draw = 0.46, fanDelay = 0.085, seatMin = [0.17, 0.115], seatWindow = [0.13, 0.16],
			slack = 0, sure = false, fumble = 0.24, buffer = 0.18,
		 },
		dmg = { live = 15, fine = 25, head = 1.6, whip = 12, whipOpen = 22, barrel = 70, parry = 40, exec = 90 },
		eye = {
			"max": 100, "min": 20, "drain": 17, "world": 0.22, "hero": 0.5, "step": 0.08, "bonus": 1.35,
			"gain": { kill = 8, head = 7, parry = 15, fine = 1, exec = 16, dodge = 4 },
		},
		lasso = {"range": 210, "pull": 430, "cd": 0.35}, flask = { heal = 45, time = 0.95, gulp = 0.55, pour = 0.6, base = 2, slow = 0.2 },
		soul = { arena = 2, camp = 0, iman = 1 }, parryHeal = 2, bossHeal = 50, exec = { at = 0.3, time = 2.4, heal = 4 }, gas = 13, ooze = 14, spikes = 12,
		radial = 0.1, silver = 1.75, souls = 1.5, sense = 235,
	 }
	WEAPON = {
		revolver = {
			"name": "Revólver", "short": "Revólver", "cap": 6, "live": 15, "fine": 25, "head": 1.6, "pellets": 1, "spread": 0, "range": 640, "air": 78,
			"shake": 2.4, "push": 1, "reach": 33,
		},
		carabina = {
			"name": "Carabina de repetición", "short": "Carabina", "cap": 8, "live": 14, "fine": 23, "head": 1.7, "pellets": 1, "spread": 0.012, "range": 780,
			"air": 50, "shake": 2, "push": 1.1, "reach": 50, "lever": 0.46, "window": [0.1, 0.25],
		},
		recortada = {
			"name": "Escopeta recortada", "short": "Recortada", "cap": 2, "live": 9, "fine": 12, "head": 1.2, "pellets": 7, "spread": 0.2, "range": 190,
			"air": 250, "shake": 6, "push": 2.4, "reach": 30, "fireDelay": 0.16, "swing": 0.1, "stop": 95,
		},
		fusil = {
			"name": "Fusil de cerrojo", "short": "Fusil", "cap": 5, "live": 50, "fine": 78, "head": 2, "pellets": 1, "spread": 0, "range": 1200, "air": 110,
			"shake": 5, "push": 2, "reach": 58, "pierce": true, "fireDelay": 0.12, "window": [0.13, 0.31], "clip": 0.85,
		},
	 }
	WEAPON_ORDER = ["revolver", "recortada", "carabina", "fusil"]


