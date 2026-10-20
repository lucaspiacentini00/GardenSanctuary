# 🌿 Garden Sanctuary

<p align="center">
  <b>Un simulador de santuario místico en 2D inspirado en la esencia de <i>Viva Piñata</i>, desarrollado con un enfoque de arquitectura limpia y escalable.</b>
</p>

---

## 📋 Sobre el Proyecto
**Garden Sanctuary** es un prototipo de videojuego de gestión y ecología mística desarrollado en **Godot 4**. El proyecto nace como una obra de ingeniería de software aplicada a los videojuegos, implementando patrones de diseño limpios (**MVC**), persistencia de datos multi-slot y un ecosistema vivo de criaturas mitológicas con un ciclo vital dinámico.

---

## 🏛️ Arquitectura Técnica (MVC)
El proyecto huye de los scripts monolíticos, estructurándose estrictamente bajo el patrón **Modelo-Vista-Controlador (MVC)**:
- **El Modelo (`jardin_modelo.gd`):** Actúa como la única fuente de la verdad. Gestiona la libreta de datos (`datos_jardin`), las reglas de negocio de las herramientas, el sistema de guardado en JSON y la lógica de atracción de visitantes/residentes.
- **La Vista y Controlador (`jardin.gd`):** Gestiona los inputs del usuario (ratón y teclado), el cursor dinámico y la renderización visual mediante señales y llamadas optimizadas.
- **Entidades Autónomas (`Fenix.gd`, `Skeleton.gd`):** Clases independientes con IA básica de merodeo por perímetros y transiciones de estado hacia el interior del santuario.

---

## ✨ Características Principales (Implementadas)
- 🛠️ **Sistema de Herramientas Dinámicas:** Cursor con rotación, escala y offset automáticos para la pala, el paquete de hierba, las semillas y la regadera.
- 🌱 **Ciclo de Cultivo Completo:** Arar terreno $\rightarrow$ Sembrar $\rightarrow$ Regar (con temporizadores asíncronos de crecimiento) $\rightarrow$ Floración con texturas personalizadas.
- 🐦 **Ecosistema de Criaturas (Fases 1 y 2):** 
  - *Visitantes del Perímetro:* Criaturas espectrales que se asoman a los bordes superiores al cumplirse requisitos de terreno (ej. cantidad de casillas de tierra o flores).
  - *Tiempo de Gracia:* Sistema de paciencia donde las criaturas esperan unos segundos antes de retirarse si el jugador altera el terreno.
- 💾 **Persistencia Multi-Slot (Save / Load):** Serialización completa del terreno y de los estados lógicos de las criaturas en archivos JSON independientes por cada hueco (`user://partida_slot_X.json`).

---

## 🎮 Controles

| Tecla / Acción | Función |
| :--- | :--- |
| **Teclas `1`, `2`, `3`, `4`** | Seleccionar herramientas (Tierra, Hierba, Agua, Semilla) |
| **Clic Izquierdo** | Aplicar la herramienta seleccionada en la celda de la cuadrícula |
| **Teclas `G` / `C`** | Guardado rápido y Carga rápida (Slot 1 por defecto) |
| **Tecla `N`** | Iniciar nueva partida (limpieza total de datos) |

---

## 🧬 Hoja de Ruta y Planificación (GDD)
El diseño del juego está estructurado bajo un ciclo vital de **5 fases progresivas** para cada criatura (Aparición, Visitante/Entrante, Residente, Enamorado y Felicidad 100%). 

Próximos hitos en desarrollo pronto:
- [ ] Interfaz de Usuario (HUD) con reloj, nivel y rueda de herramientas radial.
- [ ] Transición de `_draw()` a `TileMapLayer` y capas de profundidad (`Y-Sort`).
- [ ] Expansión del mundo (Escenas interconectadas del Santuario y el Pueblo).

---
## 📊 Estado del Proyecto (Hecho vs. Roadmap)

### ✅ Lo que ya hemos hecho (Implementado)
- [x] **Arquitectura MVC:** Separación limpia de responsabilidades entre datos, lógica y vista.
- [x] **Sistema de Cuadrícula y Herramientas:** Cursor dinámico de 16x16 con rotación, escala y offset automáticos para pala, hierba, regadera y semillas.
- [x] **Ciclo de Cultivo Completo:** Arar terreno $\rightarrow$ Sembrar $\rightarrow$ Regar (con temporizador asíncrono de crecimiento) $\rightarrow$ Floración con texturas personalizadas.
- [x] **Sistema de Criaturas (Fases 1 y 2):** 
  - *Visitantes del Perímetro:* Criaturas espectrales que se asoman a los bordes superiores al cumplirse requisitos de terreno (ej. cantidad de casillas de tierra o flores).
  - *Tiempo de Gracia:* Sistema de paciencia donde las criaturas esperan 4 segundos antes de retirarse si el jugador altera el terreno.
  - *Residentes Definitivos:* Una vez cumplidos los requisitos de residencia, la criatura cruza la frontera al interior y se queda para siempre.
- [x] **Funciones Reutilizables de Spawn/Despawn:** Gestión de entidades mediante listas (`Arrays`) para evitar duplicados y permitir múltiples criaturas de la misma especie.
- [x] **Persistencia Multi-Slot (Save / Load):** Serialización completa del terreno y de los estados lógicos de las criaturas en archivos JSON independientes por cada hueco (`user://partida_slot_X.json`).

---

### ⏳ Lo que queda por hacer más tarde (Roadmap)
- [ ] **Interfaz de Usuario (HUD):** 
  - [ ] Panel superior con nivel del jugador y reloj del ciclo día/noche.
  - [ ] Ruleta de herramientas radial inspirada en *Viva Piñata*.
  - [ ] Menú flotante interactivo para la gestión visual de los 3 *slots* de guardado.
- [ ] **Transición Visual Definitiva:** Sustitución de los rectángulos dibujados por código (`_draw()`) por capas de baldosas profesionales (`TileMapLayer` / *TileSets*) y ordenamiento de profundidad (`Y-Sort`).
- [ ] **Expansión del Mundo:** Creación de escenas independientes interconectadas para el Santuario y el Pueblo mediante zonas de transición (`Area2D`).
- [ ] **Evolución Completa del Ciclo Vital (Fases 3, 4 y 5):** Implementación de los requisitos de *Enamorado* (reproducción con elementos como dátiles) y *Felicidad 100%* para envíos al santuario central.

---

## 🛠️ Tecnologías y Entorno
- **Motor:** Godot 4.3+ (Lenguaje GDScript).
- **Control de Versiones:** Git / GitHub (Sincronización multiplataforma entre Windows 11 y MX Linux).
- **Metodología:** Desarrollo modular guiado por principios de escalabilidad y separación de responsabilidades.
