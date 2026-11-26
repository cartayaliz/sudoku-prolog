# sudoku-prolog
Solucionador de sudokus con prolog


## Backtracking en el solucionador

El solucionador `resolver_puro/2` utiliza backtracking: Prolog prueba un valor
en la primera celda vacía, y si más adelante no encuentra solución, retrocede
automáticamente y prueba el siguiente valor. 


## Comparación de rendimiento

Se midió el tiempo de resolución utilizando `get_time/1` en SWI-Prolog:

| Solucionador | Tablero | Tiempo (segundos) |
|---|---|---|
| `resolver_puro` | 4x4 (fácil) | 0.00035 |
| `resolver_puro` | 4x4 (medio) | 0.00046 |
| `resolver_clpfd`| 9x9 (fácil) | 0.02200 |
| `resolver_clpfd`| 9x9 (medio) | 0.01328 |

**Conclusión:** El solucionador 4x4 en Prolog puro es extremadamente rápido gracias al backtracking para un espacio de búsqueda pequeño. Para el 9x9, la programación con restricciones (CLP(FD)) reduce drásticamente el espacio de búsqueda mediante propagación de restricciones, logrando resolver el tablero en milisegundos. Un enfoque de fuerza bruta puro para 9x9 sería inviable en tiempo.