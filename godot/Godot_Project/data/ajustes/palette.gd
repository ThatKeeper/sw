class_name MArtPalette
extends RefCounted
## DIRECCIÓN ARTÍSTICA: toda la paleta y los parámetros visuales se ajustan aquí.
## Cada rampa va de sombra a luz. Regla: tierra apagada para el mundo; carmesí, ascua,
## oro y violeta solo para peligro, sobrenatural y combate.
# Procede de js/art/palette.js

static var PAL
static var ART


static func _arranca():
	PAL = {
		ink = "#0b0608", night = "#170c10", earth = ["#150c0e", "#21130f", "#331f17", "#4d3120", "#70492c"],
		wood = ["#1b0f0d", "#2d1b14", "#46301f", "#644629", "#8a6438", "#b48c52"], sand = ["#3a2718", "#654628", "#92693a", "#bd9355", "#dcb978", "#f2dfae"],
		bone = ["#4a3d30", "#83704f", "#b7a175", "#dfcd9f", "#f7ecca"], crimson = ["#24060b", "#4c0c15", "#7f1420", "#b71d2a", "#e53d34"],
		ember = ["#6b1f0f", "#b8400f", "#ee7a22", "#ffb93e", "#fff0b4"], violet = ["#1a0f24", "#371b49", "#633079", "#a363bb", "#dfb4f0"],
		steel = ["#141317", "#2e2c31", "#57545a", "#8f8b8c", "#d3cdc0"], dead = ["#23211c", "#454136", "#76705a", "#a9a182", "#cfc7a4"],
		cloth = ["#141318", "#23222b", "#383846", "#57576a"], skin = ["#4a2618", "#8a5233", "#bd7d4e"],
		skyCalm = ["#120b0d", "#1d1212", "#2e1d18", "#463021", "#64482d", "#89683f", "#b08d5a", "#cfb07a"],
		skyFight = ["#0d0609", "#1c090d", "#360c12", "#560f17", "#74191b", "#8f2a1f", "#ad4a26", "#cc7a38"],
		layers = { far = ["#7a5a3e", "#94714d"], mid = ["#553a2a", "#6d4d37"], near = ["#33201a", "#503426"] },
	 }
	ART = {
		density = 2, rim = 0.6, vignette = 0.12, shade = 0.42, hatch = 0.62, moodIn = 1.6, moodOut = 0.45, dust = 46, fog = 0.5, flash = 1, words = true,
		focusLines = true, stains = true,
	 }


