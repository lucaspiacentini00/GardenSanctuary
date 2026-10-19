class_name JardinModelo
extends Node

# Señal para avisar a la Vista de que un dato ha cambiado y hay que repintar
signal terreno_actualizado

# Un diccionario para guardar qué hay en cada casilla:
# clave = Vector2(x, y) ---- valor = tipo de suelo
var datos_jardin : Dictionary = {}
# Diccionario maestro para saber qué criaturas ya han aparecido en el perímetro
var criaturas_activas : Dictionary = {
	"Fenix": false,
	"Esfinge": false
	# Aquí podrás añadir más en el futuro: "Esqueleto": false, etc.
}

# Función genérica que comprueba si el jardín cumple las condiciones necesarias para atraer o mantener a una criatura
# Bandera para saber si el Fénix ya está presente en el mapa
var fenix_activo : bool = false

# Bandera para controlar si el Fénix está en su tiempo de espera antes de irse
var en_tiempo_gracia : bool = false

# Señales para comunicar cambios a la Vista (jardin.gd)
signal invocar_fenix
signal retirar_fenix

# Función genérica que comprueba los requisitos del terreno para los visitantes
func comprobar_visitante(nombre_criatura: String, tipo_suelo_requerido: String) -> void:
	var requisito_cumplido : bool = false
	
	# Recorremos la libreta para ver si existe al menos una casilla requerida
	for coordenada in datos_jardin.keys():
		if obtener_suelo(coordenada) == tipo_suelo_requerido:
			requisito_cumplido = true
			break
			
	var estaba_activo : bool = criaturas_activas.get(nombre_criatura, false)
	
	# CASO 1: Hay flor y la criatura no estaba -> ¡Invocamos a la criatura!
	if requisito_cumplido and not estaba_activo:
		criaturas_activas[nombre_criatura] = true
		en_tiempo_gracia = false
		print("[Modelo] ¡Un/a ", nombre_criatura, " ha llegado al perímetro!")
		invocar_fenix.emit()
		
	# CASO 2: Hay flor y la criatura estaba en tiempo de gracia -> ¡Cancelamos la marcha!
	elif requisito_cumplido and estaba_activo and en_tiempo_gracia:
		en_tiempo_gracia = false
		print("[Modelo] ¡Se ha plantado una nueva flor! El/La ", nombre_criatura, " cancela su marcha.")
		
	# CASO 3: Ya NO hay flor, estaba activo y NO hemos iniciado el tiempo de gracia -> Iniciamos cuenta atrás
	elif not requisito_cumplido and estaba_activo and not en_tiempo_gracia:
		en_tiempo_gracia = true
		print("[Modelo] Ya no hay flores. El/La ", nombre_criatura, " esperará 4 segundos antes de irse...")
		
		# Temporizador de cortesía de 4 segundos
		var temporizador = get_tree().create_timer(4.0)
		temporizador.timeout.connect(func():
			# Si tras los 4 segundos sigue estando en tiempo de gracia (no se plantó flor), se marcha
			if en_tiempo_gracia:
				criaturas_activas[nombre_criatura] = false
				en_tiempo_gracia = false
				print("[Modelo] El tiempo de gracia terminó. El/La ", nombre_criatura, " se retira del perímetro.")
				retirar_fenix.emit()
		)
		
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
					comprobar_visitante("Fenix", "Flor")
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
