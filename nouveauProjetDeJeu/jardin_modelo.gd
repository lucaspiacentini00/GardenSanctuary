class_name JardinModelo
extends Node

# Señal para avisar a la Vista de que un dato ha cambiado y hay que repintar
signal terreno_actualizado

# Un diccionario para guardar qué hay en cada casilla:
# clave = Vector2(x, y) ---- valor = tipo de suelo
var datos_jardin : Dictionary = {}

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
