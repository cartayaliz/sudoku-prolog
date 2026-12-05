# 🔢 Sudoku en Prolog

Un juego de Sudoku completo desarrollado en SWI-Prolog

El proyecto implementa tres modos de juego, generación dinámica de tableros y un motor de resolución basado en programación lógica y restricciones (CLP(FD)).

## 📋 Características Principales

### 🎮 Tres modos de juego:

    Solitario (Tutor): Juega a tu ritmo, con sistema de 3 vidas, pistas lógicas y explicaciones de errores.

    1 vs 1 (Clásico): Dos jugadores compiten por turnos en el mismo tablero. Gana el primero en completarlo (con sorteo aleatorio de quién empieza).

    Speed Sudoku: Dos jugadores compiten contra el reloj. Gana el que tenga más aciertos cuando el tiempo se agota.

### 🧠 Motor de Resolución:

    Solucionador 4x4 por backtracking puro.

    Solucionador 9x9 usando CLP(FD) (Programación Lógica con Restricciones) y heurística ff (First-Fail) para máxima eficiencia.

### 🔀 Variedad de Tableros:

    Aplicación de 8 transformaciones geométricas (rotaciones y reflexiones) y sus composiciones para generar múltiples tableros a partir de una solución base.

### 🛠️ Arquitectura Modular:

    Código separado por responsabilidades (logica, interfaz, tutor, versus).

## 🚀 Cómo Ejecutar el Proyecto ??

### Requisitos previos

- Tener instalado SWI-Prolog (versión 8.0 o superior).

### Instalación y ejecución

1. Clona el repositorio y accede a la carpeta

```bash
 git clone https://github.com/cartayaliz/sudoku-prolog.git
 cd sudoku-prolog
```

2. Inicia SWI-Prolog
   `swipl`

3. Carga el archivo principal y arranca el menú

```bash
[sudoku].
iniciar.
```

## 📁 Estructura del Proyecto

- sudoku.pl: Punto de entrada del programa y carga de módulos.

- interfaz.pl: Gestión de la entrada/salida (menús, impresión de tableros, lectura de jugadas).

- logica.pl: El "cerebro" del juego. Contiene las validaciones, los solucionadores (puro y CLP(FD)), el motor de pistas y las simetrías para generar más tableros.

- tutor.pl: Bucle de juego del modo individual.

- versus.pl: Bucle de juego de los modos multijugador (Clásico y Speed).

- tests.pl: Tableros de prueba y soluciones base.

## ⚙️ Detalles Técnicos

### 1. Backtracking en Prolog puro

El solucionador `resolver_puro/2` (para tableros 4x4) utiliza backtracking: Prolog prueba un valor
en la primera celda vacía, y si más adelante no encuentra solución, retrocede
automáticamente y prueba el siguiente valor.

### 2. Programación con Restricciones (CLP(FD))

Para el 9x9, se usa library(`clpfd`). En lugar de probar números al azar, se declaran las reglas del Sudoku (`all_distinct` para filas, columnas y bloques) y el motor de restricciones deduce la solución en milisegundos.

### 3. Comparación de rendimiento

Se midió el tiempo de resolución utilizando `get_time/1` en SWI-Prolog:

| Solucionador     | Tablero     | Tiempo (segundos) |
| ---------------- | ----------- | ----------------- |
| `resolver_puro`  | 4x4 (fácil) | 0.00035           |
| `resolver_puro`  | 4x4 (medio) | 0.00046           |
| `resolver_clpfd` | 9x9 (fácil) | 0.02200           |
| `resolver_clpfd` | 9x9 (medio) | 0.01328           |

**Conclusión:** El solucionador 4x4 en Prolog puro es extremadamente rápido gracias al backtracking para un espacio de búsqueda pequeño. Para el 9x9, la programación con restricciones (CLP(FD)) reduce drásticamente el espacio de búsqueda mediante propagación de restricciones, logrando resolver el tablero en milisegundos. Un enfoque de fuerza bruta puro para 9x9 sería inviable en tiempo.

### 4. Simetrías Matemáticas

Para evitar que las partidas fueran repetitivas, implementé un módulo de transformaciones geométricas (rotaciones, reflexiones y transposiciones). Cada vez que se inicia una partida, el sistema aplica una secuencia aleatoria de transformaciones al tablero base, generando una variante única. Posteriormente, el solucionador calcula la solución para garantizar la coherencia del juego.

## 🧑‍💻 Autor

    Liz Cartaya - Desarrollo completo - @cartayaliz

---

_Proyecto desarrollado para la asignatura de Programación Declarativa. Curso 2026-2027. _
