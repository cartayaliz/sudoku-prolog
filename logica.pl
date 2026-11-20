% ============================================
% logica.pl - Lógica de validación de Sudoku
% ============================================
:- consult('tests.pl').

% Caso base, lista vacía
imprimir_fila([]) :- nl.
imprimir_fila([Cabeza | Cola]):-
    (
        Cabeza == 0
        -> write(' '), write(*), write(' ')
        ;  write(' '), write(Cabeza), write(' ')
    ),
    imprimir_fila(Cola).


imprimir_tablero([]) :- nl.
imprimir_tablero([Fila | Resto]):-
    imprimir_fila(Fila),
    imprimir_tablero(Resto).


fila_valida(Tablero, Fila, Valor):-
    nth1(Fila, Tablero, FilaLista),
    \+ member(Valor, FilaLista).
    
 columna_valida(Tablero, Columna, Valor):-
    maplist(nth1(Columna), Tablero, ColumnaLista),
    \+ member(Valor, ColumnaLista).
       
cuadrante_valido(Tablero, Fila, Columna, Valor):-
    Fila_inicio is ((Fila -1) // 2)* 2 + 1,
    Columna_inicio is ((Columna -1) // 2 ) * 2 + 1,
    Fila_fin is Fila_inicio + 1,
    Columna_fin is Columna_inicio +1,
    findall(Celda,
        (between(Fila_inicio, Fila_fin, F),
         between(Columna_inicio, Columna_fin, C),
         nth1(F, Tablero, FilaActual),
         nth1(C, FilaActual, Celda)),
        CeldasCuadrante),
    \+ member(Valor, CeldasCuadrante).
jugada_valida(Tablero, Fila, Columna, Valor):-
    fila_valida(Tablero, Fila, Valor),
    columna_valida(Tablero, Columna, Valor),
    cuadrante_valido(Tablero, Fila, Columna, Valor).