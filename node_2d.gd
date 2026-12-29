extends Node2D

# Esta función maneja todas las entradas (toques, clicks, etc.)
func _unhandled_input(event: InputEvent) -> void:
	
	# Detecta si el usuario tocó la pantalla táctil del celular
	if event is InputEventScreenTouch:
		if event.pressed:
			print("¡Pantalla tocada en la posición: ", event.position)
			
	# Esto es para que también puedas probarlo con el mouse en la PC
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			print("¡Click de mouse en la posición: ", event.position)
