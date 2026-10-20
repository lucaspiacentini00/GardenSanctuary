class_name Fenix
extends Sprite2D

@export var velocidad : float = 30.0
var objetivo : Vector2 = Vector2.ZERO
var tiempo_espera : float = 0.0

# Bandera para saber si ya es residente oficial del jardín
var es_residente : bool = false

func _ready() -> void:
	modulate = Color(0.7, 0.7, 0.7, 0.6)
	elegir_punto_perimetro()

func _process(delta: float) -> void:
	position = position.move_toward(objetivo, velocidad * delta)
	
	tiempo_espera -= delta
	if position.distance_to(objetivo) < 5.0 or tiempo_espera <= 0:
		elegir_punto_perimetro()

# Función que llamaremos desde la Vista cuando cumpla los requisitos de residencia
func hacer_residente() -> void:
	es_residente = true
	print("[Fénix] ¡Requisitos cumplidos! Cruzo la frontera hacia el interior del jardín.")
	# Al volverse residente, elegimos inmediatamente un nuevo destino dentro
	elegir_punto_perimetro()

func elegir_punto_perimetro() -> void:
	var random_x = randf_range(50, 430)
	var random_y : float
	
	if es_residente:
		# Si ya es residente, vuela por todo el interior del jardín (zona de casillas)
		random_y = randf_range(60, 200)
	else:
		# Si es solo visitante, se mantiene exclusivamente en el borde superior
		random_y = randf_range(10, 40)
		
	objetivo = Vector2(random_x, random_y)
	tiempo_espera = randf_range(3.0, 6.0)
