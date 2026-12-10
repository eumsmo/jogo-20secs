class_name InteractablesController
extends Node

var interactables: Array[Interactable]

func add_under_mouse(interactable: Interactable):
	if interactables.has(interactable):
		return
	
	interactables.append(interactable)
	
	
	if interactable.auto_change_cursor and interactable.can_interact():
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func remove_under_mouse(interactable: Interactable):
	if not interactables.has(interactable):
		return
	
	interactables.erase(interactable)
	
	if interactables.size() == 0:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	else:
		for other_interactable in interactables:
			if other_interactable.auto_change_cursor and other_interactable.can_interact():
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
				return
		
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
