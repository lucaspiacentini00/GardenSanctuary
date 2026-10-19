class_name Fenix
extends Sprite2D

# Velocidad de vuelo del Fénix espectral
var velocidad : float = 30.0

# Posición objetivo a la que se va a mover
var objetivo : Vector2 = Vector2.ZERO

func _ready() -> void:
	# Modulate cambia el color y la transparencia (R, G, B, Alfa/Opacidad)
	# Le damos tono gris y 0.6 de transparencia para el efecto fantasma
	modulate = Color(0.7, 0.7, 0.7, 0.6)
	
func _process(delta: float) -> void:
	# 1. Movemos al Fénix suavemente hacia su objetivo actual
	position = position.move_toward(objetivo, velocidad * delta)
	
	# 2. Si llega muy cerca de su objetivo, elegimos uno nuevo
	if position.distance_to(objetivo) < 5.0:
		elegir_nuevo_destino()

func elegir_nuevo_destino() -> void:
	# Elegimos una posición aleatoria en la parte superior de la pantalla (el perímetro exterior)
	var random_x = randf_range(50, 430)
	var random_y = randf_range(10, 40) # Zona alta, fuera de la cuadrícula de cultivo
	objetivo = Vector2(random_x, random_y)
