# 🔢 Sudoku en Prolog

Un juego de Sudoku desarrollado en SWI-Prolog para la asignatura de Programación Declarativa.

El proyecto implementa tableros de 4×4 y 9×9, dos enfoques de resolución (backtracking en Prolog puro y programación lógica con restricciones CLP(FD)), generación dinámica de sudokus y tres modalidades de juego: Solitario (Tutor), 1 vs. 1 (Clásico) y Speed Sudoku.

## 📋 Características Principales

### 🎮 Tres modos de juego:

- **Solitario (Tutor):** Permite jugar individualmente con un sistema de 3 vidas, pistas lógicas y explicaciones de los errores cometidos.

- **1 vs. 1 (Clásico):** Dos jugadores compiten por turnos, cada uno con su propio tablero y 3 vidas. El jugador que completa primero su Sudoku gana la partida. El turno inicial se selecciona aleatoriamente.

- **Speed Sudoku:** Dos jugadores compiten contra el reloj en turnos alternos. Cada jugador acumula aciertos y dispone de 3 vidas. Cuando se agota el tiempo, gana quien tenga más aciertos; si ambos tienen la misma cantidad, se declara empate.

### 🧠 Motor de Resolución

- **Solucionador 4x4:** implementado mediante backtracking puro, probando valores y retrocediendo cuando una jugada no cumple las restricciones del Sudoku.
- **Solucionador 9x9:** implementado con CLP(FD), utilizando `all_distinct/1` para garantizar que no se repitan valores en filas, columnas y bloques.
- **Heurística First-Fail (`ff`):** aplicada mediante `labeling([ff], Vars)` para priorizar las variables con dominios más restringidos durante la búsqueda.

### 🔀 Variedad de Tableros

- Aplicación aleatoria de ocho transformaciones geométricas: identidad, reflejos, transposición, rotaciones y antitransposición.
- Posibilidad de combinar varias transformaciones sucesivas para obtener distintas disposiciones del tablero inicial.
- Generación de tableros jugables mediante el ocultamiento aleatorio de casillas.

### 🛠️ Arquitectura Modular:

Código organizado en módulos según sus responsabilidades:

- `logica.pl`: reglas, validaciones, solucionadores y generadores.
- `interfaz.pl`: menús e interacción con el usuario.
- `tutor.pl`: modo solitario.
- `versus.pl`: modos 1 vs. 1 y Speed Sudoku.
- `sudoku.pl`: punto de entrada del programa.
- `tests.pl`: tableros y soluciones de prueba.

## 🎯 Diferencias entre las modalidades de juego

Aunque las tres modalidades utilizan las reglas del Sudoku, cada una ofrece una experiencia de juego diferente:

### 🧩 Solitario (Tutor)

- **Jugadores:** 1.
- **Tableros:** permite elegir entre Sudoku 4x4 y 9x9.
- **Vidas:** 3.
- **Funcionamiento:** el jugador resuelve el tablero a su propio ritmo.
- **Ayudas:** puede solicitar pistas lógicas cuando hay una casilla con una única solución posible.
- **Errores:** las jugadas incorrectas descuentan una vida y el sistema explica el conflicto detectado.
- **Objetivo:** completar el tablero antes de perder las tres vidas.

### ⚔️ 1 vs. 1 (Clásico)

- **Jugadores:** 2.
- **Tableros:** ambos jugadores reciben una copia independiente del mismo Sudoku 9x9.
- **Vidas:** 3 por jugador.
- **Turnos:** se alternan, y el jugador que comienza se selecciona aleatoriamente.
- **Errores:** una jugada incorrecta descuenta una vida y se explica el motivo.
- **Objetivo:** completar primero el propio tablero. Si un jugador pierde todas sus vidas, gana el oponente.

### ⏱️ Speed Sudoku

- **Jugadores:** 2.
- **Tableros:** cada jugador dispone de su propio Sudoku 9x9.
- **Vidas:** 3 por jugador.
- **Turnos:** alternos; el primer turno corresponde al jugador 1.
- **Puntuación:** se contabilizan los aciertos de cada participante.
- **Tiempo:** la partida tiene un límite de tiempo establecido según la configuración. Cuando el temporizador llega a cero, se permite terminar la ronda en curso, de modo que ambos jugadores completen su turno.
- **Objetivo:** conseguir más aciertos que el rival antes de finalizar la partida.

**Finalización de la partida:**

Una vez completada la ronda en curso después de agotarse el tiempo:

- Se contabilizan los aciertos de cada jugador.
- Gana quien haya conseguido más aciertos.
- Si ambos tienen la misma cantidad de aciertos, se declara un empate.
- Se muestra el resultado final y se regresa al menú principal.

### 🚀 Cómo Ejecutar el Proyecto

### Requisitos previos

- Tener instalado SWI-Prolog.

### Instalación y ejecución

1. Clona el repositorio y accede a la carpeta del proyecto:

```bash
git clone https://github.com/cartayaliz/sudoku-prolog.git
cd sudoku-prolog
```

2. Inicia SWI-Prolog desde la carpeta del proyecto:

```bash
swipl
```

3. Carga el archivo principal:

```prolog
[sudoku].
```

4. Inicia el juego:

```prolog
iniciar.
```

El programa cargará los módulos del proyecto y mostrará el menú principal.

## 📁 Estructura del Proyecto

El proyecto está organizado en módulos para separar la lógica del juego, la interfaz y los distintos modos de participación.

- **sudoku.pl:** archivo principal y punto de entrada. Carga los módulos e inicia el menú principal.
- **logica.pl:** contiene las reglas de validación, los solucionadores 4x4 y 9x9, la generación de tableros, las pistas y las transformaciones geométricas.
- **interfaz.pl:** gestiona los menús, la entrada de datos, la visualización de tableros y los mensajes del juego.
- **tutor.pl:** implementa el modo solitario, incluyendo el sistema de vidas, las pistas y la validación de jugadas.
- **versus.pl:** implementa los modos multijugador 1 vs 1 clásico y Speed Sudoku.
- **tests.pl:** contiene tableros y soluciones utilizados para las pruebas y la generación de partidas.

## ⚙️ Detalles Técnicos

### 1. Backtracking en Prolog puro

El solucionador `resolver_puro/2`, utilizado para tableros 4x4, implementa backtracking. Prolog selecciona la primera celda vacía, prueba los valores posibles del 1 al 4 y comprueba si cada jugada cumple las reglas del Sudoku. Si posteriormente no encuentra una solución, retrocede automáticamente y prueba otro valor.

### 2. Programación con Restricciones (CLP(FD))

Para resolver los tableros 9x9 se utiliza la biblioteca `library(clpfd)`, que permite trabajar con variables y dominios finitos.

Se emplea `all_distinct/1` para establecer que los valores de cada fila, columna y bloque sean diferentes. Además, se utiliza la heurística First-Fail (`ff`), mediante `labeling([ff], Vars)`, para priorizar las variables con dominios más restringidos durante la búsqueda.

Este enfoque permite reducir el espacio de búsqueda mediante la propagación de restricciones.

### 3. Comparación de rendimiento

Se realizaron mediciones del tiempo de resolución utilizando `get_time/1` en SWI-Prolog:

| Solucionador     | Tablero     | Tiempo (segundos) |
| ---------------- | ----------- | ----------------: |
| `resolver_puro`  | 4x4 (fácil) |           0.00035 |
| `resolver_puro`  | 4x4 (medio) |           0.00046 |
| `resolver_clpfd` | 9x9 (fácil) |           0.02200 |
| `resolver_clpfd` | 9x9 (medio) |           0.01328 |

**Conclusión:** En las pruebas realizadas, el solucionador 4x4 mediante backtracking puro obtuvo tiempos inferiores al milisegundo. Para los tableros 9x9 se utiliza CLP(FD), que aprovecha la propagación de restricciones para reducir las posibilidades que deben explorarse y resolver los tableros de prueba en tiempos del orden de milisegundos.

**Nota:** Los tiempos corresponden a mediciones realizadas durante las pruebas del proyecto y pueden variar según el tablero utilizado y las condiciones de ejecución.

### 4. Simetrías Matemáticas

Para aumentar la variedad de las partidas, se implementó un conjunto de ocho transformaciones geométricas: identidad, reflejos, transposición, rotaciones y antitransposición.

El sistema selecciona y aplica transformaciones aleatorias, que también pueden combinarse sucesivamente para generar distintas disposiciones del tablero inicial. Posteriormente, se utiliza el solucionador correspondiente para obtener la solución del tablero generado.

### 5. Generación de Tableros

El proyecto contempla dos formas de generar los tableros, dependiendo de la configuración seleccionada al iniciar una partida:

- **Generación según la dificultad:** cuando el jugador selecciona un nivel de dificultad, el sistema genera un tablero ocultando una cantidad determinada de casillas de una solución válida. La cantidad de huecos depende del nivel seleccionado.
- **Generación mediante simetrías matemáticas:** cuando el jugador decide iniciar sin seleccionar una dificultad, el sistema utiliza un tablero base y aplica transformaciones geométricas aleatorias para obtener distintas disposiciones.

De esta manera, se ofrecen dos alternativas: partidas con una cantidad de huecos ajustada a la dificultad o partidas basadas en la variación geométrica de un tablero.

## 🧑‍💻 Autor

**Liz Cartaya** - Desarrollo completo - [@cartayaliz](https://github.com/cartayaliz)

---

_Proyecto desarrollado para la asignatura de Programación Declarativa. Curso 2026-2027._
