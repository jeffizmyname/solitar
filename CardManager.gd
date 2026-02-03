extends Node2D

const COLLISION_MASK_CARD = 1
cosnt COLLISION_MASK_CARD_SLOT = 2

var screen_size
var card_beeing_dragged
var is_hovering_on_card

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = rayc_check_for_card()
			if card:
				start_drag(card)
		else:
			if card_beeing_dragged:
				finish_drag()

func start_drag(card):
	card_beeing_dragged = card
	card.scale = Vector2(2, 2)

func finish_drag():
	card_beeing_dragged.scale = Vector2(2.1, 2.1)
	var card_slot_found = rayc_check_for_slot()
	if card_slot_found:
		card_beeing_dragged.position = card_slot_found.position
	card_beeing_dragged = null
	
func rayc_check_for_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT
	var res = space_state.intersect_point(parameters)
	if res.size() > 0:
		return res[0].collider.get_parent()
	return null
	
func rayc_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var res = space_state.intersect_point(parameters)
	if res.size() > 0:
		return get_card_with_h_z(res)
	return null
	
	
func get_card_with_h_z(cards):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var curr_card = cards[i].collider.get_parent()
		if curr_card.z_index > highest_z_index:
			highest_z_card = curr_card
			highest_z_index = curr_card.z_index
	return highest_z_card
	
func connect_card_signals(card):
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)
	
func on_hovered_over_card(card):
	if !is_hovering_on_card:
		is_hovering_on_card = true
	highlight_card(card, true)
	
func on_hovered_off_card(card):
	if !card_beeing_dragged:
		highlight_card(card, false)
		
		var new_card_hovered = rayc_check_for_card()
		if new_card_hovered:
			highlight_card(new_card_hovered, false)
		else:
			is_hovering_on_card = false
		
	
func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(2.1, 2.1)
	else:
		card.scale = Vector2(2, 2)
		


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if card_beeing_dragged:
		var mouse_pos = get_global_mouse_position()
		card_beeing_dragged.position = Vector2(
			clamp(mouse_pos.x, 0, screen_size.x),
			clamp(mouse_pos.y, 0, screen_size.y))
