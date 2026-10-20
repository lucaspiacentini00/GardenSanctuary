class_name JardinModelo
extends Node

# Señal para avisar a la Vista de que un dato ha cambiado y hay que repintar
signal terreno_actualizado
signal limpiar_criaturas

# Un diccionario para guardar qué hay en cada casilla:
# clave = Vector2(x, y) ---- valor = tipo de suelo
var datos_jardin : Dictionary = {}
# Diccionario maestro para saber qué criaturas ya han aparecido en el perímetro
var criaturas_activas : Dictionary = {
	"Fenix": false,
	"Skeleton": false
	# Aquí podrás añadir más en el futuro: "Esqueleto": false, etc.
}

# Configuración de lo que exige cada criatura para asomarse a visitar el perímetro
var reglas_visitantes = {
	"Fenix": {
		"suelo": "Tierra",        # Tipo de suelo que busca (ej: Tierra)
		"min_casillas": 4        # Cantidad mínima de casillas necesarias
	},
	"Skeleton": {
		"suelo": "Flor",
		"min_casillas": 2
	}
	# Aquí podrás añadir fácilmente a la Esfinge, etc. en el futuro:
	# "Esfinge": { "suelo": "Arena", "min_casillas": 6 }
}

# Configuración de lo que exige cada criatura para pasar de "Visitante" a "Residente" (entrar al jardín)
var reglas_residentes = {
	"Fenix": {
		"suelo_necesario": "TierraSembrada",  # Por ejemplo, necesita al menos una flor dentro para ser residente
		"min_casillas": 5
	},
	"Skeleton": {
		"suelo_necesario": "Flor",  # El esqueleto necesita un charco de agua para entrar
		"min_casillas": 4
	}
}

# Función genérica que comprueba si el jardín cumple las condiciones necesarias para atraer o mantener a una criatura
# Bandera para saber si el Fénix ya está presente en el mapa
var fenix_activo : bool = false
var skeleton_activo : bool = false

# Bandera para controlar si el Fénix está en su tiempo de espera antes de irse
var en_tiempo_gracia : bool = false

# Señales para comunicar cambios a la Vista (jardin.gd)
signal invocar_fenix
signal retirar_fenix

signal invocar_skeleton
signal retirar_skeleton

# Nuevas señales para avisar cuando pasan de visitantes a residentes
signal fenix_es_residente
signal skeleton_es_residente

# Diccionario para llevar la cuenta de si ya son residentes
var residentes_activos : Dictionary = {
	"Fenix": false,
	"Skeleton": false
}

func comprobar_visitante(nombre_criatura: String, _tipo_suelo_ignorado: String) -> void:
	# Si la criatura ya es residente oficial, se queda para siempre y nunca más se va
	if residentes_activos.get(nombre_criatura, false):
		return	
	
	# Si la criatura no tiene reglas definidas, salimos
	if not reglas_visitantes.has(nombre_criatura):
		return
		
	var regla = reglas_visitantes[nombre_criatura]
	var suelo_buscado = regla["suelo"]
	var minimo_necesario = regla["min_casillas"]
	
	# Contador de casillas que coinciden con el requisito
	var contador_casillas : int = 0
	for coordenada in datos_jardin.keys():
		if obtener_suelo(coordenada) == suelo_buscado:
			contador_casillas += 1
			
	var requisito_cumplido : bool = (contador_casillas >= minimo_necesario)
	var estaba_activo : bool = criaturas_activas.get(nombre_criatura, false)
	
	# CASO 1: Se alcanza el mínimo -> Invocamos al perímetro
	if requisito_cumplido and not estaba_activo:
		criaturas_activas[nombre_criatura] = true
		en_tiempo_gracia = false
		print("[Modelo] ¡El terreno cumple los requisitos! Un/a ", nombre_criatura, " visita el perímetro.")
		
		# Emitimos la señal correspondiente según la criatura
		if nombre_criatura == "Fenix":
			invocar_fenix.emit()
		elif nombre_criatura == "Skeleton":
			invocar_skeleton.emit()
		
	# CASO 2: El terreno deja de cumplir el mínimo -> Iniciamos tiempo de gracia
	elif not requisito_cumplido and estaba_activo and not en_tiempo_gracia:
		en_tiempo_gracia = true
		print("[Modelo] El terreno ya no cumple los requisitos. El/La ", nombre_criatura, " espera 4s antes de irse...")
		
		var temporizador = get_tree().create_timer(4.0)
		temporizador.timeout.connect(func():
			if en_tiempo_gracia:
				# Volvemos a contar por si acaso aró más tierra a última hora
				var cuenta_actual = 0
				for coord in datos_jardin.keys():
					if obtener_suelo(coord) == suelo_buscado:
						cuenta_actual += 1
						
				if cuenta_actual < minimo_necesario:
					criaturas_activas[nombre_criatura] = false
					en_tiempo_gracia = false
					print("[Modelo] Tiempo agotado. El/La ", nombre_criatura, " se retira.")
					
					if nombre_criatura == "Fenix":
						retirar_fenix.emit()
					elif nombre_criatura == "Skeleton":
						retirar_skeleton.emit()
				else:
					en_tiempo_gracia = false
					print("[Modelo] ¡Salvado a tiempo! El/La ", nombre_criatura, " se queda.")
		)
		
func comprobar_residencia(nombre_criatura: String) -> void:
	if not reglas_residentes.has(nombre_criatura):
		return
		
	var regla = reglas_residentes[nombre_criatura]
	var suelo_necesario = regla["suelo_necesario"]
	var min_casillas = regla["min_casillas"]
	
	# Contamos cuántas casillas cumplen el requisito de residencia
	var contador : int = 0
	for coordenada in datos_jardin.keys():
		if obtener_suelo(coordenada) == suelo_necesario:
			contador += 1
			
	var cumple_residencia : bool = (contador >= min_casillas)
	var ya_es_residente : bool = residentes_activos.get(nombre_criatura, false)
	
	# Si cumple el requisito y aún no era residente, ¡entra al jardín!
	if cumple_residencia and not ya_es_residente:
		residentes_activos[nombre_criatura] = true
		print("[Modelo] ¡", nombre_criatura, " ha cumplido los requisitos de residencia y entra al jardín!")
		
		if nombre_criatura == "Fenix":
			fenix_es_residente.emit()
		elif nombre_criatura == "Skeleton":
			skeleton_es_residente.emit()
# Devuelve el valor clave-valor de una casilla concreta
func obtener_suelo(coordenada: Vector2) -> String:
	return datos_jardin.get(coordenada, "Vacio")

# Aplica las reglas del juego según la herramienta seleccionada
func aplicar_herramienta(coordenada: Vector2, tipo_suelo_seleccionado: String) -> void:
	if tipo_suelo_seleccionado == "Semilla":
		if obtener_suelo(coordenada) == "Tierra":
			datos_jardin[coordenada] = "TierraSembrada"
			print("Semila plantanda en ", coordenada, "!")
			terreno_actualizado.emit()
		else:
			print("No se puede sembrar así! Necesita dejarlo como tierra!")
			
	elif tipo_suelo_seleccionado == "Agua":
		# Si echamos agua sobre una TierraSembrada:
		if obtener_suelo(coordenada) == "TierraSembrada":
			# 1. Cambiamos a tierra mojada / regada
			datos_jardin[coordenada] = "TierraRegada"
			print("¡Tierra regada en ", coordenada, "! Esperando crecimiento...")
			terreno_actualizado.emit()
			
			# 2. Creamos un temporizador de 2 segundos para que crezca la flor
			var temporizador = get_tree().create_timer(2.0)
			temporizador.timeout.connect(func():
				# Cuando pasen los 2s, comprobamos si sigue siendo tierra regada antes de florecer
				if obtener_suelo(coordenada) == "TierraRegada":
					datos_jardin[coordenada] = "Flor"
					print("¡La semilla ha florecido en ", coordenada, "!")
					#Comprueba que haya dos flores:
					comprobar_visitante("Skeleton", "Flor")
					#Por si acaso la tierra ya no es tierra y es TierraRegada
					comprobar_visitante("Fenix", "Tierra")
					
					comprobar_residencia("Fenix")
					comprobar_residencia("Skeleton")
					terreno_actualizado.emit()
			)
		else:
			# Si no hay semilla, riega normalmente como agua normal
			datos_jardin[coordenada] = tipo_suelo_seleccionado
			terreno_actualizado.emit()
	else:
		# Si la casilla está vacía o es tierra, la ponemos como "Hierba" (o la herramienta seleccionada)
		datos_jardin[coordenada] = tipo_suelo_seleccionado
		terreno_actualizado.emit()
		
	comprobar_visitante("Skeleton", "Flor")
	comprobar_visitante("Fenix", "Tierra")
	
	comprobar_residencia("Fenix")
	comprobar_residencia("Skeleton")
	
# Ruta donde Godot guarda los archivos de partida del usuario de forma segura
const RUTA_GUARDADO : String = "user://partida.json"

# --- FUNCIÓN PARA GUARDAR LA PARTIDA (Terreno + Criaturas) ---

# Función auxiliar para obtener la ruta del archivo según el slot (1, 2 o 3)
func _obtener_ruta_slot(slot: int) -> String:
	return "user://partida_slot_" + str(slot) + ".json"

# --- GUARDAR PARTIDA EN UN SLOT ESPECÍFICO ---
func guardar_partida(slot: int = 1) -> void:
	var datos_para_guardar : Dictionary = {}
	
	var jardin_dict : Dictionary = {}
	for coord in datos_jardin.keys():
		var clave_texto : String = str(coord.x) + "," + str(coord.y)
		jardin_dict[clave_texto] = datos_jardin[coord]
	datos_para_guardar["jardin"] = jardin_dict
	datos_para_guardar["criaturas_activas"] = criaturas_activas
	datos_para_guardar["residentes_activos"] = residentes_activos
	
	var ruta = _obtener_ruta_slot(slot)
	var archivo = FileAccess.open(ruta, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(datos_para_guardar))
		archivo.close()
		print("[Modelo] ¡Partida guardada con éxito en el Slot ", slot, "!")
	else:
		print("[Modelo] Error al intentar guardar en el Slot ", slot)

# --- CARGAR PARTIDA DESDE UN SLOT ESPECÍFICO ---
func cargar_partida(slot: int = 1) -> void:
	var ruta = _obtener_ruta_slot(slot)
	if not FileAccess.file_exists(ruta):
		print("[Modelo] No hay ninguna partida guardada en el Slot ", slot)
		return
		
	limpiar_criaturas.emit()
		
	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo:
		var texto_json = archivo.get_as_text()
		archivo.close()
		
		var json = JSON.new()
		if json.parse(texto_json) == OK:
			var datos_cargados : Dictionary = json.data
			
			datos_jardin.clear()
			if datos_cargados.has("jardin"):
				var jardin_dict = datos_cargados["jardin"]
				for clave_texto in jardin_dict.keys():
					var partes = clave_texto.split(",")
					if partes.size() == 2:
						var coord = Vector2(partes[0].to_float(), partes[1].to_float())
						datos_jardin[coord] = jardin_dict[clave_texto]
						
			if datos_cargados.has("criaturas_activas"):
				criaturas_activas = datos_cargados["criaturas_activas"]
			if datos_cargados.has("residentes_activos"):
				residentes_activos = datos_cargados["residentes_activos"]
				
			print("[Modelo] ¡Partida cargada con éxito desde el Slot ", slot, "!")
			terreno_actualizado.emit()
			
			for criatura in criaturas_activas.keys():
				if criaturas_activas[criatura]:
					if criatura == "Fenix": invocar_fenix.emit()
					if criatura == "Skeleton": invocar_skeleton.emit()
					
			for criatura in residentes_activos.keys():
				if residentes_activos[criatura]:
					if criatura == "Fenix": fenix_es_residente.emit()
					if criatura == "Skeleton": skeleton_es_residente.emit()

# --- FUNCIÓN PARA REINICIAR / NUEVA PARTIDA ---
func nueva_partida() -> void:
	# 1. Limpiamos las casillas del jardín
	datos_jardin.clear()
	
	# 2. Reiniciamos los estados de las criaturas
	for criatura in criaturas_activas.keys():
		criaturas_activas[criatura] = false
	for criatura in residentes_activos.keys():
		residentes_activos[criatura] = false
		
	en_tiempo_gracia = false
	
	# 3. Si existe el archivo guardado, lo eliminamos del disco
	if FileAccess.file_exists(RUTA_GUARDADO):
		DirAccess.remove_absolute(RUTA_GUARDADO)
		print("[Modelo] Archivo de guardado previo eliminado.")
		
	print("[Modelo] ¡Nueva partida iniciada! Jardín limpio.")
	
	# 4. Avisamos a la Vista para que limpie la pantalla
	terreno_actualizado.emit()
