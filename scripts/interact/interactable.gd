class_name Interactable
extends Area3D

signal on_clicked
signal on_hover
signal on_unhover

var auto_change_cursor := true

func _ready() -> void:
	input_event.connect(event_handle)
	mouse_entered.connect(hovered)
	mouse_exited.connect(unhovered)

func event_handle(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT and event.is_pressed():
			clicked()

func clicked() -> bool:
	on_clicked.emit()
	return true

func can_interact() -> bool:
	return true

func hovered():
	Game.instance.interactor.add_under_mouse(self)
	
	on_hover.emit()

func unhovered():
	Game.instance.interactor.remove_under_mouse(self)
	
	on_unhover.emit()

func _exit_tree() -> void:
	Game.instance.interactor.remove_under_mouse(self)

func disable_interactable():
	input_ray_pickable = false

func enable_interactable():
	input_ray_pickable = true

func is_enabled() -> bool:
	return input_ray_pickable and process_mode != PROCESS_MODE_DISABLED
