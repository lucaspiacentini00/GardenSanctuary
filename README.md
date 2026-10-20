# 📜 GAME DESIGN DOCUMENT (GDD)
## 🌿 Project: Garden Sanctuary (Nombre provisional)

---

### 1. Visión General del Juego
* **Concepto:** Juego de gestión de un santuario místico 2D inspirado en la esencia de *Viva Piñata*, adaptado a un tono de folclore, mitología y espíritus olvidados (con un estilo visual pulido tipo *Cult of the Lamb* / *Stardew Valley*).
* **Bucle Principal (*Gameplay Loop*):**
  1. Modificar y cuidar el terreno (tierra, hierba, camino, agua, vegetación).
  2. Atraer a espíritus y criaturas mitológicas en su **forma espectral / decrépita** (visitantes).
  3. Cumplir sus requisitos de hábitat y alimentación para "despertarlas" a su **forma mística llena de color** (residentes).
  4. **Pueblo y Comercio:** Acceso a un mercado para comprar/vender flores, frutos, decoraciones y herramientas.
  5. **Grimorio Místico:** Enciclopedia del santuario para seguir el progreso de descubrimientos y requisitos.
  6. **Alquimia / Mutaciones de Color (Shinies):** Sistema avanzado donde alimentar a las criaturas con ciertos minerales o plantas raras altera su paleta de color.

---

### 2. Especificaciones Técnicas y Entorno Dual
* **Motor:** **Godot 4**
  * **PC Fijo (Win 11 1080p | i5-10600K + RTX 3060 Ti + 16GB RAM):** Modo *Forward+ / Mobile* para desarrollo de arte HD, efectos de luz 2D avanzada, partículas y compilación rápida.
  * **Portátil (MX Linux 1366x768 | APU AMD R5 + 240GB SSD):** Modo *Compatibility (OpenGL 3.3)* para programación ligera y portátil en ruta.
* **Control de Versiones y Nube:** Repositorio privado en **GitHub** (Sincronización mediante `git push` / `git pull`).
* **Resolución Interna (Pixel-Perfect):** `480x270` o `640x360` (Escalado nítido a 1080p/4K).
* **Cámara y Perspectiva:** Vista superior 2D (*Top-Down*) con ordenamiento de profundidad `Y-Sort`.
* **Controles:** El jugador controla un **Cursor Mágico** (compatible con Ratón en PC, Mando/Joystick y Pantalla Táctil).

---

### 3. La Mascota Guía y NPCs
* **Mascota Guía:** Espíritu alado esférico y esponjoso (inspiración visual en *Kuriboh Alado*).
  * Tutorial e introducción al lore.
  * Alertas en tiempo real cuando entra un visitante.
  * Acceso directo al inventario y al Grimorio.
* **NPCs en el Jardín (Inspiración Leafos / Seedos):**
  * Personajes que se pasean por el santuario ofreciendo diálogo, pistas de criaturas, semillas gratuitas o rumores sobre el folclore.

---

### 4. Sistema de Terreno, Herramientas y Tiempo
* **Herramientas Principales:**
  * **Pala:** Modifica casillas entre Tierra / Hierba / Camino / Agua. Se mejora para romper obstáculos y **agrandar el tamaño físico del jardín**.
  * **Regadera:** Acelera el crecimiento de semillas y flores.
  * **Bolsa de Semillas:** Selección de cultivos y vegetación.
* **Ciclo Día/Noche y Tiempo:**
  * Tiempo dinámico en tiempo real (no skipeable/sin descanso directo).
  * Algunas criaturas y espíritus **solo aparecen durante la noche**.
* **Expansión y Exploración:**
  * El jardín principal crece en superficie con las mejoras de pala.
  * En fases más avanzadas se desbloquean **áreas/biomas externos explorables** (pantano, ruinas, bosque profundo) para descubrir nuevas especies.

---

### 5. Interacción y Economía
* **Economía:** Moneda obtenida principalmente mediante la venta de cultivos, frutos y productos en el Pueblo.
* **Dinámica de Ecosistema:** Las criaturas interactúan entre sí. Existirán tensiones, persecuciones y rivalidades naturales entre especies (ej. depredadores/presas o enfrentamientos de territorio).

---

### 6. Primeras Criaturas de Prueba (Fase de Prototipo)

> *Nota: La jerarquía de niveles por avance de jugador (de criaturas sencillas a criaturas legendarias/dragones) se implementará más adelante.*

#### A. El Fénix (*Phoenix*)
* **Forma Visitante (Espectro):** Pájaro momificado / marchito envuelto en vendas y humo gris.
* **Requisitos de Visita:** 4 casillas de Arena + 1 Árbol de Dátiles.
* **Requisitos de Residencia:** Comer 1 *Dátil*.
* **Efecto Despertar:** Explosión de plumas de fuego ardiente (Rojo/Dorado).
* **Mutación "Fuego Helado" (Shiny):** Alimentar con *Flor de Niebla* ➔ Llamas Azul Eléctrico y Mármol.

#### B. La Esfinge (*Sphinx*)
* **Forma Visitante (Espectro):** Sombra translúcida de arena, trapos antiguos y un ala rota.
* **Requisitos de Visita:** 6 casillas de Arena.
* **Requisitos de Residencia:** Tener 1 *Monolito de Piedra* (comprado en el pueblo) en el jardín.
* **Efecto Despertar:** Pelaje dorado brillante, alas majestuosas y gemas.
* *(Fase Futura)* **Mutación "Esmeralda" (Shiny):** Comer una esmeralda comprada en el pueblo.

#### C. Rey Esqueleto (*Skeleton King*)
* **Forma Visitante (Espectro):** Esqueleto con huesos faltantes y una corona envejecida/oxidada. **Aparece solo de noche**.
* **Requisitos de Visita:** 2 Antorchas encendidas + Muro de Piedra.
* **Requisitos de Residencia:** Alimentar con 1 *Gema de Cuarzo*.
* **Efecto Despertar:** Guardián de piedra pulida con runas místicas brillantes.
* *(Fase Futura)* **Mutación "Armado" (Shiny):** Reparar una espada rota en el jardín (Mecánica estilo Bart) ➔ Rey Esqueleto con armadura y espada.

### 📌 Regla de Oro de Desarrollo (Metodología de Aprendizaje)
- **Paso a paso estricto:** Queda prohibido dar bloques de código enteros para copiar y pegar. Cada concepto, lógica o línea de código debe desglosarse y construirse de forma interactiva y progresiva para priorizar el aprendizaje técnico.
- **Enfoque Pragmático y Reutilizable:** Al desarrollar sistemas estructurales o repetitivos (como IA de criaturas, gestores de inventario, etc.), es recomendable pensar en una arquitectura flexible que facilite su reutilización a futuro, evitando soluciones innecesariamente rígidas, pero manteniendo la agilidad propia de la fase de prototipado.
- **Sistema de Persistencia (Save / Load):** Pendiente de implementar. Será necesario serializar el diccionario `datos_jardin` y el estado de las criaturas para guardarlo en un archivo local y evitar pérdida de datos al cerrar el juego.

### 🧬 Sistema de Progresión y Requisitos de las Criaturas (Fases de Vida)
El ciclo de vida y estado de cualquier criatura en el santuario se divide en 5 fases progresivas:
1. **Requisito de Aparición (Visitante / Rompimiento de Récord):** Permite que la criatura aparezca por primera vez en el mundo/perímetro (ej. alcanzar un nivel determinado o desbloquear una herramienta/bioma).
2. **Requisito de Visitante/Entrante:** Permite que la criatura (hasta ahora merodeando fuera) cruce la frontera y entre al jardín para explorar en busca de su siguiente evolución (ej. tener un número mínimo de casillas de cierto tipo).
3. **Requisito de Residente:** La condición definitiva para que la criatura se quede a vivir para siempre en el jardín, cambiando su forma decrépita/espectral por su versión definitiva y radiante en su *prime* (ej. consumir o interactuar con elementos específicos del terreno).
4. **Requisito de Enamorado:** Condición previa para que dos ejemplares de la misma especie puedan reproducirse y tener descendencia (ej. comer un alimento concreto como un dátil).
5. **Requisito de Felicidad 100% / Envío (Versión Avanzada):** Fase final orientada al endgame donde la criatura alcanza la plenitud máxima para misiones especiales o envíos (ej. comer varios elementos para ser enviada al santuario central).


### 🎨 Plan de Transición Visual y Arte Definitivo
- **Momento de Transición:** Una vez consolidado el bucle jugable base (*Core Loop*) y el Sistema de Guardado/Carga, se iniciará la fase de sustitución visual.
- **Implementación de Terreno (`TileMapLayer`):** Sustitución de la función `_draw()` por capas de baldosas (*TileMaps*) para renderizar césped, tierra, agua y caminos con estética Pixel Art profesional.
- **Profundidad 2D (`Y-Sort`):** Activación de ordenamiento en el eje Y para que los personajes, árboles y criaturas tapen o se superpongan correctamente según su posición.
- **Expansión del Mundo (Escenas e Interconexión):** Creación de escenas independientes para el santuario (`jardin.tscn`) y el pueblo (`pueblo.tscn`), conectadas mediante zonas de transición (`Area2D`).
