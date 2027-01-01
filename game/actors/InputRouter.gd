extends Node

var auto_melee := false
var auto_fire := false

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_Q:
			auto_melee = not auto_melee
		if event.keycode == KEY_E:
			auto_fire = not auto_fire
		Events.fx.emit("mode", Vector3.ZERO, int(auto_melee) + 2 * int(auto_fire))

func _physics_process(_delta: float) -> void:
	var axis := Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W)))
	Events.move.emit(axis.limit_length())
	Events.aim.emit(get_viewport().get_mouse_position(), auto_fire)
	if auto_melee or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		Events.swing.emit()
	if auto_fire or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		Events.fire.emit()
