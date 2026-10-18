extends Node2D

# Una casilla de 16x16:
const TAMANO_CASILLA : int = 16

@onready var cursor_pala : Sprite2D = $CursorPala

# Un diccionario para guardar qué hay en cada casilla:
# clave = Vector2(x, y) ---- valor = tipo de suelo
var datos_jardin : Dictionary = {}

#El tipo de suelo por defecto (tecla 2):
var tipo_suelo_seleccionado : String = "Hierba"

var textura_pala = preload("res://pala.png")
var textura_regadera = preload("res://regadera.png")
var textura_herbPack = preload("res://herbPack.png")

var configuracion_herramientas = {
	"Tierra": {
		"textura": textura_pala,
		"escala": Vector2(0.06, 0.06),
		"offset": Vector2(0.0, -730.0),
		"rotacion": 0
	},
	"Hierba": {
		"textura": textura_herbPack,
		"escala": Vector2(0.04, 0.04),
		"offset": Vector2(-1000.0, -1300.0),
		"rotacion": 100
	},
	"Agua": {
		"textura": textura_regadera,
		"escala": Vector2(0.06, 0.06),
		"offset": Vector2(-90.0, -1000.0),
		"rotacion": 0
	}
}

# Función para aplicar la herramienta de golpe
func cambiar_herramienta(nuevo_tipo: String) -> void:
	if tipo_suelo_seleccionado != nuevo_tipo:
		tipo_suelo_seleccionado = nuevo_tipo
		
		# Buscamos la configuración en el diccionario
		var config = configuracion_herramientas[nuevo_tipo]
		
		# Aplicamos todo automáticamente sin repetir código
		cursor_pala.texture = config["textura"]
		cursor_pala.scale = config["escala"]
		cursor_pala.offset = config["offset"]
		cursor_pala.rotation_degrees = config["rotacion"]
		
		print("Herramienta cambiada a: ", nuevo_tipo)

func _ready() -> void:
	print("--- SISTEMA DE TERRENO INICIADO ---")
	print("Seleccionado por defecto: Hierba (Pulsa 1 para Tierra, 2 para Hierba)")
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	cursor_pala.texture = textura_pala

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			cambiar_herramienta("Tierra")
		elif event.keycode == KEY_2:
			cambiar_herramienta("Hierba")
		elif event.keycode == KEY_3:
			cambiar_herramienta("Agua")

func _process(_delta: float) -> void:
	var pos_raton : Vector2 = get_global_mouse_position()
	var celda_x : int = int(pos_raton.x / TAMANO_CASILLA)
	var celda_y : int = int(pos_raton.y / TAMANO_CASILLA)
	
	# Mover el cursor visual
	cursor_pala.position = Vector2(celda_x * TAMANO_CASILLA, celda_y * TAMANO_CASILLA)
	
	# Al hacer clic izquierdo, modificamos la casilla
	if Input.is_action_just_pressed("click_izquierdo"):
		var coordenada : Vector2 = Vector2(celda_x, celda_y)
		
		# Si la casilla está vacía o es tierra, la ponemos como "Hierba"
		datos_jardin[coordenada] = tipo_suelo_seleccionado
		# Le decimos a Godot: "Oye, los datos han cambiado, por favor vuelve a pintar la pantalla"
		queue_redraw()
		
func _draw() -> void:
	
	for coordenada in datos_jardin.keys():
		# Checkea dónde exactamente tiene que ir el cuadrado verde y
		# cómo tiene que pintarlo:
		var esq_x : float = coordenada.x * TAMANO_CASILLA
		var esq_y : float = coordenada.y * TAMANO_CASILLA
		
		# Pintará un rectángulo de 16x16 empezando por lo horizontal y acabando en lo vertical en 16x16.
		var rectangulo : Rect2 = Rect2(esq_x, esq_y, TAMANO_CASILLA, TAMANO_CASILLA)
		
		#Recoge el clave-valor 
		var tipo_suelo : String = datos_jardin[coordenada]
		
		var color_a_pintar : Color
		
		# Va al diccionario y checkea si qué valor tiene la casilla en x coordenadas.
		# Y luego dependiendo de cuál valor tiene elige un color. Y luego en el draw_rect
		# pinta ese color en el rectángulo 2D.
		match tipo_suelo: #Match es como un IF
			"Hierba" : 
				color_a_pintar = Color(0.3, 0.7, 0.2)
			"Tierra" :
				color_a_pintar = Color(0.55, 0.35, 0.15)
			"Agua" :
				color_a_pintar = Color.BLUE
			_: #Por defecto si hay un error.
				color_a_pintar = Color(1, 1, 1)
		draw_rect(rectangulo, color_a_pintar)
