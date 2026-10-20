extends Node2D

# Una casilla de 16x16:
const TAMANO_CASILLA : int = 16

@onready var cursor_pala : Sprite2D = $CursorPala

# Instanciamos el Modelo (El Cerebro con la memoria y reglas)
var modelo : JardinModelo = JardinModelo.new()

# El tipo de suelo por defecto (tecla 2):
var tipo_suelo_seleccionado : String = "Hierba"

var textura_pala = preload("res://pala.png")
var textura_regadera = preload("res://regadera.png")
var textura_herbPack = preload("res://herbPack.png")
var textura_semilla = preload("res://semillaPlantar.png")
var textura_flor = preload("res://flor1.png")
var textura_fenix = preload("res://fenix.png")
var textura_skeleton = preload("res://skeleton.png")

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
	},
	"Semilla": {
		"textura": textura_semilla,
		"escala": Vector2(0.06, 0.06),
		"offset": Vector2(-200.0, -700.0),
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
	print("--- ARQUITECTURA MVC EN EL SANTUARIO INICIADA ---")
	print("Seleccionado por defecto: Hierba (Pulsa 1 para Tierra, 2 para Hierba)")
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	# Añadimos el nodo del modelo y conectamos la señal para redibujar
	add_child(modelo)
	modelo.terreno_actualizado.connect(queue_redraw)
	
	cursor_pala.texture = textura_pala
	
	# Conexión para limpiar el mundo antes de cargar una partida
	modelo.limpiar_criaturas.connect(destruir_todas_criaturas)
	
# Conexiones del Fénix guardando cada instancia en su lista
	modelo.invocar_fenix.connect(func():
		var nuevo_fenix = spawnear_criatura(Fenix, textura_fenix, Vector2(0.05, 0.05), Vector2(240, 20), "[Vista] ¡Un nuevo Fénix ha aparecido en el perímetro!")
		fenixes_activos.append(nuevo_fenix)
	)
	modelo.retirar_fenix.connect(func():
		# Si se retiran por falta de terreno, retiramos el último o todos los no residentes
		if fenixes_activos.size() > 0:
			var fenix_a_borrar = fenixes_activos.pop_back()
			desaparecer_criatura(fenix_a_borrar, "[Vista] Un Fénix se ha marchado del perímetro.")
	)
	modelo.fenix_es_residente.connect(func():
		# Hacemos residentes a todos los fénix activos que no lo fueran
		for fenix in fenixes_activos:
			if fenix != null and fenix.has_method("hacer_residente"):
				fenix.hacer_residente()
	)
	
	# Conexiones del Skeleton usando el mismo principio de listas
	modelo.invocar_skeleton.connect(func():
		var nuevo_skeleton = spawnear_criatura(Skeleton, textura_skeleton, Vector2(0.05, 0.05), Vector2(240, 20), "[Vista] ¡Un nuevo Esqueleto ha aparecido en el perímetro!")
		skeletons_activos.append(nuevo_skeleton)
	)
	modelo.retirar_skeleton.connect(func():
		if skeletons_activos.size() > 0:
			var skeleton_a_borrar = skeletons_activos.pop_back()
			desaparecer_criatura(skeleton_a_borrar, "[Vista] Un Esqueleto se ha marchado del perímetro.")
	)
	
	modelo.cargar_partida()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			cambiar_herramienta("Tierra")
		elif event.keycode == KEY_2:
			cambiar_herramienta("Hierba")
		elif event.keycode == KEY_3:
			cambiar_herramienta("Agua")
		elif event.keycode == KEY_4:
			cambiar_herramienta("Semilla")
		elif event.keycode == KEY_G:
			modelo.guardar_partida(1)
		elif event.keycode == KEY_C:
			modelo.cargar_partida(1)
		elif event.keycode == KEY_N:
			modelo.nueva_partida()

func _process(_delta: float) -> void:
	var pos_raton : Vector2 = get_global_mouse_position()
	var celda_x : int = int(pos_raton.x / TAMANO_CASILLA)
	var celda_y : int = int(pos_raton.y / TAMANO_CASILLA)
	
	# Mover el cursor visual
	cursor_pala.position = Vector2(celda_x * TAMANO_CASILLA, celda_y * TAMANO_CASILLA)
	
	# Al hacer clic izquierdo, le pedimos al Modelo que procese la modificación de la casilla
	if Input.is_action_just_pressed("click_izquierdo"):
		var coordenada : Vector2 = Vector2(celda_x, celda_y)
		modelo.aplicar_herramienta(coordenada, tipo_suelo_seleccionado)

# Array para guardar la referencia del Fénix en pantalla
var fenixes_activos : Array[Node2D] = []
var skeletons_activos : Array[Node2D] = []

# Función genérica para crear (spawnear) cualquier criatura
func spawnear_criatura(clase_criatura, textura_obj: Texture2D, escala: Vector2, posicion: Vector2, mensaje: String) -> Node2D:
	var instancia = clase_criatura.new()
	instancia.texture = textura_obj
	instancia.scale = escala
	instancia.position = posicion
	add_child(instancia)
	print(mensaje)
	return instancia

# Función genérica para borrar (desaparecer) cualquier criatura
func desaparecer_criatura(instancia: Node2D, mensaje: String) -> Node2D:
	if instancia != null:
		instancia.queue_free()
		print(mensaje)
	return null
	
	
func _draw() -> void:
	
	for coordenada in modelo.datos_jardin.keys():
		# Checkea dónde exactamente tiene que ir el cuadrado verde y
		# cómo tiene que pintarlo:
		var esq_x : float = coordenada.x * TAMANO_CASILLA
		var esq_y : float = coordenada.y * TAMANO_CASILLA
		
		# Pintará un rectángulo de 16x16 empezando por lo horizontal y acabando en lo vertical en 16x16.
		var rectangulo : Rect2 = Rect2(esq_x, esq_y, TAMANO_CASILLA, TAMANO_CASILLA)
		
		# Recoge el clave-valor desde el modelo
		var tipo_suelo : String = modelo.obtener_suelo(coordenada)
		
		var color_a_pintar : Color
		
		# CASO ESPECIAL: Si es TierraSembrada, lo dibujamos entero aquí y pasamos a la siguiente casilla
		if tipo_suelo == "TierraSembrada":
			draw_rect(rectangulo, Color8(140, 90, 40)) # Fondo marrón
			draw_rect(Rect2(esq_x + 3, esq_y + 4, 2, 2), Color8(20, 20, 20))    # Puntito 1
			draw_rect(Rect2(esq_x + 10, esq_y + 11, 2, 2), Color8(20, 20, 20)) # Puntito 2
			draw_rect(Rect2(esq_x + 12, esq_y + 3, 2, 2), Color8(20, 20, 20))  # Puntito 3
			continue # Salta a la siguiente coordenada del bucle para no hacer el draw_rect de abajo
		
		if tipo_suelo == "TierraRegada":
			# 1. Fondo marrón oscuro (tierra mojada)
			draw_rect(rectangulo, Color8(100, 60, 20))
			
			# 2. Puntitos negros de la semilla
			draw_rect(Rect2(esq_x + 3, esq_y + 4, 2, 2), Color8(20, 20, 20))
			draw_rect(Rect2(esq_x + 10, esq_y + 11, 2, 2), Color8(20, 20, 20))
			
			# 3. Un pequeño reflejo azulado/celeste simulando el agua de la regadera
			draw_rect(Rect2(esq_x + 12, esq_y + 8, 2, 2), Color8(100, 180, 255))
			continue

		# Va al diccionario y checkea qué valor tiene la casilla en x coordenadas.
		# Y luego dependiendo de cuál valor tiene elige un color. Y luego en el draw_rect
		# pinta ese color en el rectángulo 2D.
		match tipo_suelo: # Match es como un IF
			"Hierba" : 
				color_a_pintar = Color(0.3, 0.7, 0.2)
			"Tierra" :
				color_a_pintar = Color(0.55, 0.35, 0.15)
			"Agua" :
				color_a_pintar = Color.BLUE
			"Flor":
				# 1. Primero pintamos el fondo de tierra marrón liso
				draw_rect(rectangulo, Color8(140, 90, 40))
				
				# 2. Dibujamos la textura de la flor encima del fondo.
				# 'rectangulo' es la zona de 16x16 donde va. 'false' es para que no use modulación.
				draw_texture_rect(textura_flor, rectangulo, false)
				
				# Importante: Usamos 'continue' para saltar a la siguiente casilla del bucle 'for'
				# y así evitar que se ejecute el draw_rect final que está fuera del match.
				continue
			_: # Por defecto si hay un error.
				color_a_pintar = Color(1, 1, 1)
		draw_rect(rectangulo, color_a_pintar)

# Función para barrer y destruir cualquier criatura activa en la escena
func destruir_todas_criaturas() -> void:
	# Borramos todos los fénix de la lista
	for fenix in fenixes_activos:
		if fenix != null:
			fenix.queue_free()
	fenixes_activos.clear()
	
	# Borramos todos los esqueletos de la lista
	for skeleton in skeletons_activos:
		if skeleton != null:
			skeleton.queue_free()
	skeletons_activos.clear()
	
	print("[Vista] Todas las criaturas del mundo han sido limpiadas para recargar.")
