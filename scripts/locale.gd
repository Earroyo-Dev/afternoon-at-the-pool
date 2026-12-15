extends Node
## Lightweight English / Spanish localization lookup shared by menus, HUD,
## Pool Journal, lost items, and swimmer dialogues.

const ES := {
	# Title screen
	"Continue": "Continuar",
	"Play": "Jugar",
	"New swim": "Nuevo nado",
	"Settings": "Ajustes",
	"Credits": "Créditos",
	"Created by": "Creado por",
	"Engine": "Motor",
	"Pool music (CC0 1.0)": "Música de la piscina (CC0 1.0)",
	"Ambience, water & UI audio (CC0 1.0)": "Ambiente, agua y audio de menús (CC0 1.0)",
	"Thank you for spending an afternoon at the pool.": "Gracias por pasar una tarde en la piscina.",
	"Quit": "Salir",
	"Start a new swim?": "¿Empezar un nuevo nado?",
	"This clears your saved progress. Settings are kept.": "Esto borra tu progreso guardado. Tus ajustes se conservan.",
	"Start new swim": "Empezar nuevo nado",
	"Cancel": "Cancelar",

	# Pause menu & Controls overlay
	"Paused": "En pausa",
	"Resume": "Reanudar",
	"Journal": "Diario",
	"Controls": "Controles",
	"Photo mode": "Modo foto",
	"Mouse / Right stick: orbit    Scroll: zoom    Space / F12: photo    H: hide hint    Esc / B: back": "Ratón / Stick derecho: orbitar    Rueda: zoom    Espacio / F12: foto    H: ocultar guía    Esc / B: volver",
	"Photo saved!": "¡Foto guardada!",
	"Could not save photo.": "No se pudo guardar la foto.",
	"Quit to title": "Volver al título",
	"Quit game": "Salir del juego",
	"Back": "Volver",
	"Action": "Acción",
	"Keyboard & mouse": "Teclado y ratón",
	"Gamepad": "Control",
	"Swim": "Nadar",
	"Swim fast": "Nadar rápido",
	"Shift": "Shift",
	"Left trigger": "Gatillo izquierdo",
	"WASD or arrow keys": "WASD o flechas",
	"Left stick": "Stick izquierdo",
	"Look around": "Mirar alrededor",
	"Mouse": "Ratón",
	"Right stick": "Stick derecho",
	"Dive": "Bucear",
	"Ctrl or C": "Ctrl o C",
	"B or right trigger": "B o gatillo derecho",
	"Rise": "Subir",
	"Space": "Espacio",
	"A": "A",
	"Interact": "Interactuar",
	"Pause / resume": "Pausa / reanudar",
	"Pause": "Pausa",
	"Esc": "Esc",
	"Start": "Start",

	# Settings menu
	"Camera & Display": "Cámara y pantalla",
	"Mouse sensitivity": "Sensibilidad del ratón",
	"Gamepad sensitivity": "Sensibilidad del control",
	"Field of view": "Campo de visión",
	"Invert vertical look": "Invertir eje vertical",
	"Fullscreen": "Pantalla completa",
	"Shadows": "Sombras",
	"Glint assist": "Asistencia de destello",
	"Audio & Language": "Audio e idioma",
	"Audio": "Audio",
	"Master volume": "Volumen general",
	"Music volume": "Volumen de música",
	"Ambience volume": "Volumen de ambiente",
	"Effects volume": "Volumen de efectos",
	"Language": "Idioma",
	"Text size": "Tamaño de texto",
	"Time of day": "Hora del día",
	"Auto": "Automática",
	"Midday": "Mediodía",
	"Sunset": "Atardecer",
	"Night": "Noche",
	"Swimsuit": "Traje de baño",
	"Classic": "Clásico",
	"Ocean": "Océano",
	"Coral": "Coral",
	"Mint": "Menta",
	"Lavender": "Lavanda",
	"Sunflower": "Girasol",

	# HUD & prompts
	"WASD / arrows: swim    Shift / LT: fast    Mouse: look\nCtrl or C: dive    Space: rise    E / X: interact\nTab / Y: journal    Esc / Start: pause": "WASD / flechas: nadar    Shift / LT: rápido    Ratón: mirar\nCtrl o C: bucear    Espacio: subir    E / X: interactuar\nTab / Y: diario    Esc / Start: pausa",
	"Press E / X to pick up": "Pulsa E / X para recoger",
	"Press E / X to climb the diving board": "Pulsa E / X para subir al trampolín",
	"Press E / X to climb out of the pool": "Pulsa E / X para salir de la piscina",
	"Press E / X to rest on the lounger": "Pulsa E / X para descansar en la tumbona",
	"Move or press E / Space to stand up": "Muévete o pulsa E / Espacio para levantarte",
	"Press Space / A to flip!": "¡Pulsa Espacio / A para hacer una voltereta!",
	"Press Space / A to climb out": "Pulsa Espacio / A para salir por el borde",
	"Press E / X to ride the beach scooter": "Pulsa E / X para subir al scooter",
	"Press E / X to get off scooter    Space / A: hop": "Pulsa E / X para bajar del scooter    Espacio / A: saltar",
	"Press E / X to sit on the bench": "Pulsa E / X para sentarte en el banco",
	"Press E / X for fresh lemonade": "Pulsa E / X para tomar limonada fresca",
	"Press E / X to toggle the radio": "Pulsa E / X para encender/apagar la radio",
	"Press E / X to toggle the shower": "Pulsa E / X para abrir/cerrar la ducha",
	"GOAL! Beach soccer: %d": "¡GOL! Fútbol playero: %d",
	"Refreshing chilled lemonade!": "¡Limonada fresca y fría!",
	"Set cup down at the bar.": "Dejaste el vaso en la barra.",
	"Radio on": "Radio encendida",
	"Radio off": "Radio apagada",
	"Outdoor shower on": "Ducha exterior abierta",
	"Outdoor shower off": "Ducha exterior cerrada",
	"Pool Courtyard": "Patio de la piscina",
	"Sunset Terrace Bar": "Terraza Bar del Atardecer",
	"Palm Cabanas": "Cabañas de Palmeras",
	"Beach Soccer Lawn": "Cancha de Césped",
	"Golden Beach": "Playa Dorada",
	"Ocean Sunset Pier": "Muelle del Atardecer",
	"Nice shot! Goals: %d": "¡Buen tiro! Goles: %d",
	"Memory unlocked: %s": "Recuerdo desbloqueado: %s",
	"Returned: %d / %d": "Devueltos: %d / %d",
	"Carrying: %s": "Llevas: %s",

	# Encounter complete card
	"Encounter complete": "Encuentro completado",
	"You returned the blue fish bracelet to its owner.": "Le devolviste la pulsera del pez azul a su dueña.",
	"All treasures returned": "Todos los tesoros devueltos",
	"You returned all lost treasures to the swimmers by the pool.": "Devolviste todos los tesoros perdidos a los nadadores de la piscina.",
	"Return to title": "Volver al título",
	"Keep swimming": "Seguir nadando",

	# Pool Journal
	"Pool Journal": "Diario de la piscina",
	"Swimmers": "Nadadores",
	"Memories": "Recuerdos",
	"Memories: %d / %d": "Recuerdos: %d / %d",
	"Unlocked": "Desbloqueado",
	"Not yet": "Pendiente",
	"Sunlit deck stroll": "Paseo por el borde soleado",
	"Climb out of the pool via a chrome ladder.": "Sal de la piscina usando una escalera cromada.",
	"Poolside lounger rest": "Descanso en la tumbona",
	"Stretch out and relax on a poolside lounger.": "Recuéstate a descansar en una tumbona junto a la piscina.",
	"Acrobatic dive": "Clavado acrobático",
	"Perform a mid-air flip off the diving board.": "Haz una voltereta en el aire desde el trampolín.",
	"Rubber duck friend": "Amigo patito de hule",
	"Nudge the floating yellow rubber duck.": "Empuja suavemente al patito de hule amarillo.",
	"Beach ball goal": "Gol con la pelota de playa",
	"Push the beach ball into the floating goal hoop.": "Mete la pelota de playa dentro del aro flotante.",
	"Sunset photographer": "Fotógrafo del atardecer",
	"Take a snapshot in Photo mode.": "Captura una foto en el Modo foto.",
	"Boardwalk cruiser": "Paseo en scooter",
	"Ride the beach scooter around the resort.": "Recorre el resort montado en el scooter playero.",
	"Sunset bar break": "Descanso en el bar",
	"Grab fresh lemonade at the Sunset Terrace Bar.": "Toma una limonada fresca en la Terraza Bar del Atardecer.",
	"Beach soccer star": "Estrella del fútbol playero",
	"Kick the soccer ball into the lawn goal.": "Mete el balón de fútbol en la portería del césped.",
	"Every treasure found": "Todos los tesoros encontrados",
	"Return all five lost treasures around the pool.": "Devuelve los cinco tesoros perdidos alrededor de la piscina.",
	"Look at the fairy lights coming on—everyone's staying until the stars come out!": "¡Mira cómo se encienden las guirnaldas—todos se quedan hasta que salgan las estrellas!",
	"With my red goggles back and the water turning gold, I could swim laps all evening.": "Con mis gafas rojas de vuelta y el agua dorada, podría nadar toda la tarde.",
	"Glad everyone found what they dropped—the sunset reflects off the tiles so softly now.": "Qué alegría que todos recuperaran lo perdido—el atardecer se refleja suavemente en los azulejos.",
	"Listen to the evening crickets starting up by the fence. Best afternoon at the pool all summer.": "Escucha cómo empiezan los grillos junto a la cerca. La mejor tarde en la piscina de todo el verano.",
	"The painted seashell shines even warmer in this light—thanks for bringing the whole pool together.": "La caracola pintada brilla aún más cálida con esta luz—gracias por unir a toda la piscina.",
	"Girl by the diving board": "Chica junto al trampolín",
	"Swimmer on the east deck": "Nadador en el borde este",
	"Swimmer on the west edge": "Nadador en el borde oeste",
	"Swimmer by the northeast ladder": "Nadadora junto a la escalera noreste",
	"Swimmer by the southeast umbrella": "Nadadora bajo la sombrilla sureste",
	"Poolside swimmer": "Nadador en la piscina",
	"Not met yet": "Sin conocer",
	"Looking": "Buscando",
	"Carrying": "Llevando",
	"Returned": "Devuelto",
	"Returned %s.": "Devuelto: %s.",
	"Carrying %s — return it at the surface.": "En tu mano: %s — sube a la superficie para entregar.",
	"Swim along the pool edges to meet this swimmer.": "Nada por los bordes de la piscina para conocer a esta persona.",

	# Lost items
	"Fish bracelet": "Pulsera del pez azul",
	"A bracelet with a tiny blue fish bead.": "Una pulsera con una pequeña cuenta de pez azul.",
	"Press E / X to give the bracelet": "Pulsa E / X para entregar la pulsera del pez azul",
	"Red goggles": "Gafas rojas",
	"A pair of bright red swimming goggles.": "Un par de gafas de natación de color rojo brillante.",
	"Press E / X to give the goggles": "Pulsa E / X para entregar las gafas rojas",
	"Locker key": "Llave de casillero",
	"A brass locker key on a bright green wrist band.": "Una llave de casillero de latón con una cinta verde brillante.",
	"Press E / X to give the key": "Pulsa E / X para entregar la llave de casillero",
	"Silver starfish": "Estrella de mar plateada",
	"A silver starfish with a tiny pearl at the center.": "Una estrella de mar plateada con una pequeña perla en el centro.",
	"Press E / X to give the silver starfish": "Pulsa E / X para entregar la estrella de mar plateada",
	"Painted seashell": "Caracola pintada",
	"A turquoise seashell painted with delicate gold stripes.": "Una caracola pintada de color turquesa con rayas doradas.",
	"Press E / X to give the seashell": "Pulsa E / X para entregar la caracola pintada",
	"Turquoise Ocean": "Océano turquesa",
	"Press E / X to climb onto the pier": "Pulsa E / X para subir al muelle",
	"Press E / X to ride the paddleboard": "Pulsa E / X para subir a la tabla de paddle",
	"Press E / X to get off paddleboard": "Pulsa E / X para bajar de la tabla de paddle",
	"Ocean explorer": "Explorador del océano",
	"Cruise the turquoise ocean on the stand-up paddleboard.": "Recorre el océano turquesa en la tabla de paddle surf.",

	# Swimmer dialogues
	"My blue fish bracelet slipped off when I jumped in.": "Mi pulsera del pez azul se me resbaló cuando me lancé al agua.",
	"Did you find my blue fish bracelet?": "¿Encontraste mi pulsera del pez azul?",
	"My blue fish bracelet! Thank you—I thought it was gone for good.": "¡Mi pulsera del pez azul! Gracias, pensé que se había perdido para siempre.",
	"My bracelet feels much safer back on my wrist.": "Mi pulsera se siente mucho más segura de vuelta en mi muñeca.",

	"My red goggles slipped off out in this lane—I can't see a thing in this glare.": "Mis gafas rojas se me cayeron en este carril; no veo nada con este reflejo.",
	"Wait—are those my red goggles?": "Espera... ¿esas son mis gafas rojas?",
	"My red goggles! Now I can actually see underwater again—thank you!": "¡Mis gafas rojas! Ahora sí puedo ver bajo el agua otra vez, ¡gracias!",
	"Everything looks twice as bright with my red goggles back on.": "Todo se ve el doble de claro con mis gafas rojas puestas.",

	"My locker key slipped off my wrist by the southwest ladder.": "Mi llave de casillero se me soltó de la muñeca junto a la escalera suroeste.",
	"Hey—is that my locker key on the green band?": "Oye... ¿esa es mi llave de casillero con la cinta verde?",
	"My locker key! Thank you—I was worried I'd have to walk home in my swimsuit!": "¡Mi llave de casillero! ¡Gracias, temía tener que volver a casa en traje de baño!",
	"Keeping my locker key double-looped—oh, I saw a painted seashell sink near the orange float!": "Ahora llevaré mi llave de casillero con doble vuelta... ¡ah, vi hundirse una caracola pintada bajo el flotador naranja!",

	"My silver starfish slipped off my chain by the northeast ladder.": "Mi estrella de mar plateada se soltó de mi cadena junto a la escalera noreste.",
	"Wait—is that my silver starfish?": "Espera... ¿esa es mi estrella de mar plateada?",
	"My silver starfish! Thank you—I wore it all summer.": "¡Mi estrella de mar plateada! Gracias, la llevé puesta todo el verano.",
	"I'll keep the clasp on my silver starfish checked before my next dive.": "Revisaré bien el broche de mi estrella de mar plateada antes del próximo clavado.",

	"My painted seashell drifted off near the orange float—maybe the swimmer across the pool saw it sink.": "Mi caracola pintada se alejó cerca del flotador naranja; tal vez el nadador al otro lado la vio hundirse.",
	"Oh! Is that my painted seashell?": "¡Oh! ¿Esa es mi caracola pintada?",
	"My painted seashell! Thank you—I painted those gold stripes right on the beach.": "¡Mi caracola pintada! Gracias, le pinté esas rayas doradas en la playa.",
	"I'll keep my painted seashell tucked safely in my towel pocket now.": "Ahora guardaré mi caracola pintada bien segura en el bolsillo de mi toalla.",
}

var _override_language := ""


func _ready() -> void:
	if "--autotest" in OS.get_cmdline_user_args():
		_override_language = "en"


func current_language() -> String:
	if not _override_language.is_empty():
		return _override_language
	return GameSettings.language


func set_test_override(lang: String) -> void:
	_override_language = lang


func language_display_name(code: String) -> String:
	return "Español" if code == "es" else "English"


func t(english: String) -> String:
	if current_language() == "es" and ES.has(english):
		return String(ES[english])
	return english


func fmt(english_template: String, args: Array) -> String:
	return t(english_template) % args
