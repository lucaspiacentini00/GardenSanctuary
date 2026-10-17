extends Node2D

const TAMANO_CASILLA : int = 16

@onready var cursor_visual : ColorRect = $ColorRect

# Un diccionario para guardar qué hay en cada casilla: clave = Vector2(x, y), valor = tipo de suelo
var datos_jardin : Dictionary = {}

func _ready() -> void:
	print("--- SISTEMA DE TERRENO INICIADO ---")

func _process(_delta: float) -> void:
	var pos_raton : Vector2 = get_global_mouse_position()
	var celda_x : int = int(pos_raton.x / TAMANO_CASILLA)
	var celda_y : int = int(pos_raton.y / TAMANO_CASILLA)
	
	# Mover el cursor visual
	cursor_visual.position = Vector2(celda_x * TAMANO_CASILLA, celda_y * TAMANO_CASILLA)
	
	# Al hacer clic izquierdo, modificamos la casilla
	if Input.is_action_just_pressed("click_izquierdo"):
		var coordenada : Vector2 = Vector2(celda_x, celda_y)
		
		# Si la casilla está vacía o es tierra, la ponemos como "Hierba"
		datos_jardin[coordenada] = "Hierba"
		print("Has arado/cambiado la casilla ", coordenada, " a: ", datos_jardin[coordenada])
