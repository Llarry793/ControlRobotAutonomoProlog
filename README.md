# FireRobot Agent 🤖🔥
**Agente reactivo basado en reglas de producción implementado en Prolog para un robot extintor de incendios.** El agente navega de forma autónoma por un mundo en cuadrícula de 10×10, evita obstáculos, gestiona su nivel de batería y apaga los focos de calor que detecta mediante sus sensores.

***
## Descripción
Este programa implementa el comportamiento de un agente autónomo que opera sobre el simulador `firerobot`. El agente utiliza un sistema de **reglas de producción** (LHS `==>` RHS) evaluadas en cada ciclo de ejecución: lee los sensores del entorno, evalúa las condiciones de cada regla y ejecuta la acción correspondiente. El diseño es completamente **reactivo**: no planifica ni mantiene memoria a largo plazo; cada decisión depende únicamente del estado perceptual actual.

El mundo de simulación es una cuadrícula 10×10 con tres obstáculos fijos en las posiciones `[2,3]`, `[7,8]` y `[6,3]`. Las casillas pueden ser normales (blancas), negras (zona de recarga de batería) o la base de salida del robot.

***
## Sensores utilizados
El agente toma sus decisiones a partir de los siguientes sensores:

| Sensor | Valores posibles | Descripción |
|--------|-----------------|-------------|
| `sensor(batt, X)` | `low`, `dead`, `notequal(low)` | Nivel de batería |
| `sensor(cell, X)` | `black`, `normal`, `base` | Tipo de casilla donde está el robot |
| `sensor(light, X)` | `dark`, `normal`, `bright` | Luminosidad de la casilla frontal (oscura = negra/pared, brillante = fuego) |
| `sensor(temp, X)` | `up`, `equal`, `down` | Gradiente de temperatura (indica dirección del calor/fuego) |
| `sensor(prox, X)` | `true`, `false` | Presencia de obstáculo inmediato al frente |

***
## Acciones disponibles
| Acción | Descripción |
|--------|-------------|
| `fwd` | Avanza una casilla hacia adelante |
| `turnR` | Gira 90° a la derecha |
| `turnL` | Gira 90° a la izquierda |
| `put-out` | Dispara el extintor para apagar el fuego |
| `stop` | Detiene el robot (fin de la ejecución) |

***
## Reglas de comportamiento
El agente define **14 reglas de producción** organizadas por prioridad implícita (orden de declaración):
### Reglas de control del ciclo de vida
| Regla | Condición | Acción |
|-------|-----------|--------|
| `stop` | Hecho `at_end` presente | Detener el robot |
| `suicide` | Batería `dead` | Insertar `at_end` → parada controlada |
| `init` | Hecho `at_start` | Inicializar mundo (tamaño 10, obstáculos, eliminar `at_start`) |
### Gestión de batería baja (`batt = low`)
Cuando la batería está baja el robot prioriza mantenerse en las casillas negras (zona de recarga) siguiendo estas reglas:

| Regla | Casilla actual | Casilla frontal | Obstáculo | Acción |
|-------|---------------|-----------------|-----------|--------|
| `bateriaBaja1` | negra | oscura (negra) | no | `fwd` |
| `bateriaBaja2` | negra | oscura (negra) | sí | `turnR, turnR` (180°) |
| `bateriaBaja3` | negra | normal (blanca) | no | `turnR` |
| `bateriaBaja4` | normal | — | no | `fwd` |
| `bateriaBaja5` | normal | — | sí | `turnR` |
### Navegación hacia el fuego (batería normal)
El robot usa el sensor de temperatura como gradiente de navegación para localizar el fuego:

| Regla | Temperatura | Casilla frontal | Acción |
|-------|-------------|-----------------|--------|
| `negrasDelante` | `up` (calor) | oscura | `fwd` |
| `negrasDerecha` | `equal` | oscura | `turnR` |
| `negrasAtras` | `down` (frío) | oscura | `turnL, turnL, fwd` |
| `blancaDelante` | `up` (calor) | normal, sin obstáculo | `fwd` |
| `blancaDerecha` | `equal` | normal | `turnL` |
| `blancaAtras` | `down` (frío) | normal | `turnL, turnL` |
### Reglas de emergencia y extinción
| Regla | Condición | Acción |
|-------|-----------|--------|
| `salirBase` | Casilla = `base` | `fwd, turnL, fwd` (salir de la base) |
| `forward1` | Sin obstáculo, casilla normal | `fwd` |
| `evitarObstaculo` | Obstáculo al frente | `turnR, fwd, turnL, fwd` |
| `apagaFuego` | Temperatura `up` + luz brillante (fuego detectado) | `put-out` |

***
## Entorno de ejecución
```
Mundo:        Cuadrícula 10×10
Obstáculos:   [2,3], [7,8], [6,3]
Simulador:    firerobot (módulo Prolog externo: :-[firerobot])
Motor:        Intérprete de reglas de producción de firerobot
```

El módulo `firerobot` proporciona el intérprete de reglas y el simulador del entorno. El fichero `Pr3-4.pl` contiene únicamente la **base de conocimiento del agente** (hechos iniciales, predicados dinámicos y reglas de comportamiento).

***
## Requisitos
- **SWI-Prolog** 8.x o superior
- Módulo `firerobot.pl` en el mismo directorio (proporcionado por el entorno de prácticas)

***
## Ejecución
1. Asegúrate de tener `firerobot.pl` en el mismo directorio que `Pr3-4.pl`.
2. Abre SWI-Prolog y carga el fichero:
   ```prolog
   ?- [pr3-4].
   ```
3. El simulador lanzará automáticamente el intérprete de reglas. El robot empezará a ejecutar ciclos leyendo sensores y disparando reglas hasta alcanzar el estado `at_end`.

***
## Estructura del fichero
```prolog
Pr3-4.pl
 ├── Módulos dinámicos     → fact/1, fire/1, obstacles/1, world_size/1
 ├── things_to_vanish      → limpia la BD antes de cada ejecución
 ├── initial_facts         → [at_start]
 ├── starting_actions      → [read_sensors]
 ├── Reglas de ciclo       → stop, suicide, init
 ├── Reglas batería baja   → bateriaBaja1..5
 ├── Reglas navegación     → negrasDelante, negrasDerecha, negrasAtras,
 │                           blancaDelante, blancaDerecha, blancaAtras
 └── Reglas emergencia     → salirBase, forward1, evitarObstaculo, apagaFuego
```

***
## Posibles mejoras
- Implementar **memoria a corto plazo** para recordar posiciones de fuego ya visitadas y evitar ciclos.
- Añadir una **regla de reorientación** más sofisticada cuando el robot queda atrapado entre obstáculos.
- Incorporar **planificación** (A* sobre la cuadrícula conocida) para un desplazamiento más eficiente hacia el fuego.
- Extender la gestión de batería para que el robot **vuelva activamente a la base** cuando el nivel sea crítico.

***
## Autor
Desarrollado por **Óscar Herreros** como práctica de Inteligencia Artificial (Prolog / Sistemas Basados en Reglas de Producción).
