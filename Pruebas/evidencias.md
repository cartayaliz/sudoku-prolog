## Evidencias de pruebas – Validación de tableros Sudoku

### Archivo probado:

logica.pl

### Entorno:

SWI-Prolog 9.0.4

Fecha: 9 de diciembre de 2026.

1. Carga del archivo
   Consulta ejecutada:
   ?- consult('logica.pl').

Resultado obtenido:
true.

Conclusión: El archivo se carga correctamente y sus predicados están disponibles.

2. Validación de un tablero correcto
   Consulta ejecutada:
   ?- tablero_valido([
   [1,0,0,4],
   [0,4,1,0],
   [0,1,4,0],
   [4,0,0,1]
   ]).

Resultado obtenido:
true.

Conclusión: El sistema acepta un tablero que cumple las reglas iniciales del Sudoku.

3. Detección de números repetidos en una fila
   Consulta ejecutada:
   ?- tablero_valido([
   [1,1,0,4],
   [0,4,1,0],
   [0,1,4,0],
   [4,0,0,1]
   ]).

Resultado obtenido:
false.

Conclusión: El sistema rechaza tableros que contienen números repetidos en una misma fila.

4. Detección de valores fuera del rango permitido
   Consulta ejecutada:
   ?- tablero_valido([
   [1,0,0,5],
   [0,4,1,0],
   [0,1,4,0],
   [4,0,0,1]
   ]).

Resultado obtenido:
false.

Conclusión: El sistema rechaza valores fuera del rango permitido para un Sudoku 4x4.

5. Detección de números repetidos en una columna
   Consulta ejecutada:
   ?- tablero_valido([
   [1,0,0,0],
   [1,0,0,0],
   [0,0,0,0],
   [0,0,0,0]
   ]).

Resultado obtenido:
false.

Conclusión: El sistema detecta números repetidos en una misma columna.

![Validaciones 2 ~ 5 ](/Pruebas/Validaciones1.png)

6. Detección de números repetidos en un bloque
   Consulta ejecutada:
   ?- tablero_valido([
   [1,0,0,0],
   [0,1,0,0],
   [0,0,0,0],
   [0,0,0,0]
   ]).

Resultado obtenido:
false.

Conclusión: El sistema detecta números repetidos dentro de un mismo bloque 2x2.

7. Detección de dimensiones incorrectas
   Consulta ejecutada:
   ?- tablero_valido([
   [1,0,0],
   [0,4,1],
   [0,1,4],
   [4,0,0]
   ]).

Resultado obtenido:
false.

Conclusion: El sistema rechaza tableros cuyas dimensiones no corresponden a un Sudoku 4x4 o 9x9.

8. Resolución correcta de un Sudoku 4x4
   Consulta ejecutada:
   ?- resolver_puro([
   [1,0,0,4],
   [0,4,1,0],
   [0,1,4,0],
   [4,0,0,1]
   ], Solucion).

Resultado obtenido:
Solucion = [
[1,2,3,4],
[3,4,1,2],
[2,1,4,3],
[4,3,2,1]
].

Conclusión: El solucionador puro encuentra una solución válida para un tablero 4x4.

9. Rechazo de un tablero inválido por el solucionador
   Consulta ejecutada:
   ?- resolver_puro([
   [1,1,0,0],
   [0,0,0,0],
   [0,0,0,0],
   [0,0,0,0]
   ], Solucion).

Resultado obtenido:
false.

Conclusión: El solucionador puro rechaza un tablero que contiene números repetidos antes de intentar resolverlo.

![Validaciones 6 ~ 9](/Pruebas/Validaciones2.png)

10. Rechazo de un tablero 9x9 por el solucionador 4x4
    Consulta ejecutada: Se proporcionó un tablero vacío de 9x9 a resolver_puro/2.

![Validación Tablero 9x9](/Pruebas/Validacion%209x9.png)

Resultado obtenido:
false.

Conclusión: El solucionador puro comprueba que el tablero recibido tenga el tamaño correspondiente.

11. Validación de un tablero vacío 9x9
    Consulta ejecutada:
    ?- length(Fila, 9),
    maplist(=(0), Fila),
    length(Tablero, 9),
    maplist(=(Fila), Tablero),
    tablero_valido(Tablero).

Resultado obtenido: true, con un tablero de nueve filas y nueve columnas.

![Validación Tablero vacío](/Pruebas/Validacion%20Tvacio.png)

Conclusión: El sistema acepta correctamente un tablero 9x9 vacío, donde todas las casillas contienen el valor 0.

12. Detección de un tablero sin solución

**Tablero probado:**

```prolog
[
    [0,3,1,0],
    [0,0,0,0],
    [0,0,0,2],
    [0,4,0,0]
]
```

**Primera consulta:** `tablero_valido/1`.

Resultado obtenido: `true`.

**Segunda consulta:** Se utilizó un verificador independiente con restricciones CLP(FD) para buscar una solución.

Resultado obtenido: `false`.

**Conclusión:** El tablero no presenta números repetidos ni valores fuera del rango permitido, por lo que supera la validación inicial. Sin embargo, no existe una forma de completarlo respetando las reglas del Sudoku.

![Validación Tablero sin Solución](/Pruebas/Validación12.png)
