class_name UIManager
extends Control

static var instance: UIManager

@export var shader: ShaderController
@export var intro: IntroManager
@export var settings: SettingsControl

func _init() -> void:
	instance = self
