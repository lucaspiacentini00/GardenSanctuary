class_name Skeleton
extends Sprite2D

# Velocidad de movimiento del Esqueleto espectral
@export var velocidad : float = 25.0

# Posición objetivo a la que se va a mover en el perímetro
var objetivo : Vector2 = Vector2.ZERO
var tiempo_espera : float = 0.0

func _ready() -> void:
	# Aspecto visual inicial: tono grisáceo/azulado y semi-transparente (efecto espectral)
	modulate = Color(0.6, 0.6, 0.8, 0.6)
	elegir_punto_perimetro()

func _process(delta: float) -> void:
	# 1. Movemos al esqueleto suavemente hacia su objetivo actual
	position = position.move_toward(objetivo, velocidad * delta)
	
	# 2. Control de tiempo y distancia para elegir nuevos destinos de merodeo
	tiempo_espera -= delta
	if position.distance_to(objetivo) < 5.0 or tiempo_espera <= 0:
		elegir_punto_perimetro()

func elegir_punto_perimetro() -> void:
	# Elige una posición aleatoria en el perímetro exterior superior
	var random_x = randf_range(50, 430)
	var random_y = randf_range(10, 40)
	objetivo = Vector2(random_x, random_y)
	
	tiempo_espera = randf_range(3.0, 6.0)
