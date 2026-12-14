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

	# HUD & prompts
	"WASD / arrows: swim    Shift / LT: fast    Mouse: look\nCtrl or C: dive    Space: rise    E / X: interact\nTab / Y: journal    Esc / Start: pause": "WASD / flechas: nadar    Shift / LT: rápido    Ratón: mirar\nCtrl o C: bucear    Espacio: subir    E / X: interactuar\nTab / Y: diario    Esc / Start: pausa",
	"Press E / X to pick up": "Pulsa E / X para recoger",
	"Press E / X to climb the diving board": "Pulsa E / X para subir al trampolín",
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
	"Carrying %s — return it at the surface.": "Llevas %s — devuélvelo en la superficie.",
	"Swim along the pool edges to meet this swimmer.": "Nada por los bordes de la piscina para conocer a esta persona.",

	# Lost items
	"Fish bracelet": "Pulsera del pez azul",
	"A bracelet with a tiny blue fish bead.": "Una pulsera con una pequeña cuenta de pez azul.",
	"Press E / X to give the bracelet": "Pulsa E / X para entregar la pulsera",
	"Red goggles": "Gafas rojas",
	"A pair of bright red swimming goggles.": "Un par de gafas de natación de color rojo brillante.",
	"Press E / X to give the goggles": "Pulsa E / X para entregar las gafas",
	"Locker key": "Llave de casillero",
	"A brass locker key on a bright green wrist coil.": "Una llave de latón con una pulsera verde brillante.",
	"Press E / X to give the key": "Pulsa E / X para entregar la llave",
	"Silver starfish": "Estrella de mar plateada",
	"A silver starfish charm with a tiny pearl at the center.": "Un dije plateado de estrella de mar con una pequeña perla.",
	"Press E / X to give the starfish charm": "Pulsa E / X para entregar la estrella de mar",
	"Painted seashell": "Caracola pintada",
	"A turquoise seashell painted with delicate gold stripes.": "Una caracola turquesa pintada con delicadas rayas doradas.",
	"Press E / X to give the seashell": "Pulsa E / X para entregar la caracola",

	# Swimmer dialogues
	"It slipped off when I jumped in.": "Se me resbaló cuando me lancé al agua.",
	"Did you find my fish?": "¿Encontraste mi pececito?",
	"My blue fish! Thank you—I thought it was gone for good.": "¡Mi pez azul! Gracias, pensé que se había perdido para siempre.",
	"It feels much safer back on my wrist.": "Se siente mucho más segura de vuelta en mi muñeca.",

	"My red goggles slipped off out in this lane—I can't see a thing in this glare.": "Se me cayeron las gafas rojas en este carril; no veo nada con este reflejo.",
	"Wait—are those my red goggles?": "Espera... ¿esas son mis gafas rojas?",
	"My red goggles! Now I can actually see underwater again—thank you!": "¡Mis gafas rojas! Ahora sí podré ver bajo el agua otra vez, ¡gracias!",
	"Everything looks twice as bright with these back on.": "Todo se ve el doble de claro con ellas puestas.",

	"My locker key slipped off my wrist by the southwest ladder.": "Se me soltó la llave del casillero cerca de la escalera suroeste.",
	"Hey—is that my green wrist coil?": "Oye... ¿esa es mi pulsera verde?",
	"My locker key! Thank you—I was worried I'd have to walk home in my swimsuit!": "¡Mi llave del casillero! ¡Gracias, temía tener que volver a casa en traje de baño!",
	"Keeping this wrist coil double-looped—oh, I saw something turquoise sink right under the orange float!": "De ahora en adelante la llevaré con doble vuelta... ¡ah, vi algo turquesa hundirse justo bajo el flotador naranja!",

	"My silver starfish charm slipped off my chain by the northeast ladder.": "Mi dije plateado de estrella de mar se soltó de la cadena junto a la escalera noreste.",
	"Wait—is that my silver starfish?": "Espera... ¿esa es mi estrella de mar plateada?",
	"My silver starfish! Thank you—I wore it all summer.": "¡Mi estrella de mar plateada! Gracias, la llevé puesta todo el verano.",
	"I'll keep the clasp checked before my next dive.": "Revisaré bien el broche antes del próximo clavado.",

	"My painted seashell drifted off near the orange float—maybe the swimmer across the pool saw it sink.": "Mi caracola pintada se fue cerca del flotador naranja; tal vez el nadador al otro lado la vio hundirse.",
	"Oh! Is that my painted turquoise seashell?": "¡Oh! ¿Esa es mi caracola turquesa pintada?",
	"My seashell! Thank you—I painted those gold stripes right on the beach.": "¡Mi caracola! Gracias, pinté esas rayas doradas en la playa.",
	"I'll keep it tucked safely in my towel pocket now.": "Ahora la guardaré bien segura en el bolsillo de mi toalla.",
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
