class_name DialogueReader
extends RefCounted
## Validates an EncounterDialogue resource and selects the line matching the
## live encounter state without failing if authored text is left blank.

enum Phase {
	LOOKING,
	CARRYING,
	RETURNED,
}


## Checks required lines and emits author warnings naming any missing fields.
static func validate(dialogue: EncounterDialogue, source := "EncounterDialogue") -> PackedStringArray:
	var missing := PackedStringArray()
	if dialogue == null:
		missing.append("dialogue")
		push_warning("%s has no EncounterDialogue resource assigned." % source)
		return missing
	for field in ["hint_line", "carrying_line", "returned_line"]:
		var value := String(dialogue.get(field)).strip_edges()
		if value.is_empty():
			missing.append(field)
			push_warning("%s is missing authored text for '%s'." % [source, field])
	return missing


## Returns the line spoken when the swimmer approaches at the surface.
static func line_for_surface_approach(dialogue: EncounterDialogue, phase: int) -> String:
	if dialogue == null:
		return ""
	match phase:
		Phase.LOOKING:
			return dialogue.hint_line.strip_edges()
		Phase.CARRYING:
			return dialogue.carrying_line.strip_edges()
		Phase.RETURNED:
			var after := dialogue.after_return_line.strip_edges()
			if not after.is_empty():
				return after
			return dialogue.returned_line.strip_edges()
	return ""


## Returns the line spoken immediately upon handing over the lost item.
static func line_for_handover(dialogue: EncounterDialogue) -> String:
	if dialogue == null:
		return ""
	return dialogue.returned_line.strip_edges()
