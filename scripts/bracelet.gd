extends LostItem
## The lost fish bracelet under the diving board.


func _init() -> void:
	encounter_id = &"fish_bracelet"
	item_name = "Fish bracelet"
	description = "A bracelet with a tiny blue fish bead."
	handover_prompt = "Press E / X to give the bracelet"
