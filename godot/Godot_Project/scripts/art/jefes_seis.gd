class_name MArtJefesSeis
extends RefCounted
## LOS JEFES DE LA LEALTAD. Los de tamaño humano pasan por figure(): mismo esqueleto, cada uno con su ropa, su cabeza y lo que lleva en la mano.
# Procede de js/art/jefes-seis.js



static func _arranca():
	JS.asigna(Bestiario.has_, [{ ruelas = 1, luna = 1, prieto = 1, grillo = 1, rosaura = 1, jonas = 1, maquinista = 1, sujeto = 1, falsario = 1, traidor = 1 }])
	Bestiario._arranca_MArtJefesSeis()


