extends Node2D

# Tamaño de cada casilla en píxeles (Pixel Art de 16x16)
const TAMANO_CASILLA : int = 16

func _ready() -> void:
	print("--- SANTUARIO MÍSTICO INICIADO ---")
	print("Lógica del Jardín cargada correctamente.")

func _process(_delta: float) -> void:
	# 1. Obtener la posición actual del ratón en pantalla
	var pos_raton : Vector2 = get_global_mouse_position()
	
	# 2. Convertir esa posición a coordenadas de la cuadrícula (Grid)
	var celda_x : int = int(pos_raton.x / TAMANO_CASILLA)
	var celda_y : int = int(pos_raton.y / TAMANO_CASILLA)
	
	# 3. Detectar si el jugador pulsa el botón izquierdo del ratón
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		print("Clic en la casilla del jardín: X = ", celda_x, " | Y = ", celda_y)
