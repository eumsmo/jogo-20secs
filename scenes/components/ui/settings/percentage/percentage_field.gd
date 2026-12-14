class_name PercentageField
extends HBoxContainer

@export var progress: ProgressBar
@export var percentage_shown: Label
@export var more_button: BaseButton
@export var less_button: BaseButton

signal changed(value: float)

var value:
	set(val):
		progress.value = val
		update_visual()
	get():
		return progress.value

func update_visual() -> void:
	var p_value = progress.value
	var percentage = roundi(value * 100.0)
	percentage_shown.text = "{0}%".format([percentage])
	
	less_button.visible = (p_value != 0.0)
	more_button.visible = (p_value != 1.0)
	
	changed.emit(p_value)

func press_more() -> void:
	if progress.value == 1.0:
		return
	
	progress.value += progress.step
	update_visual()

func press_less() -> void:
	if progress.value == 0.0:
		return
	
	progress.value -= progress.step
	update_visual()
