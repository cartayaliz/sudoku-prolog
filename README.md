# sudoku-prolog
Solucionador de sudokus con prolog


## Backtracking en el solucionador

El solucionador `resolver_puro/2` utiliza backtracking: Prolog prueba un valor
en la primera celda vacía, y si más adelante no encuentra solución, retrocede
automáticamente y prueba el siguiente valor. 
