% ============================================
% logica.pl - Lógica de validación de Sudoku
% ============================================
:- consult('tests.pl').
:- use_module(library(clpfd)).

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

% ============================================
% cuadrante_valido/4: valida el bloque de una celda.
% Funciona para tableros 4x4 (bloques 2x2) y 9x9 (bloques 3x3)
% porque el tamano del bloque se calcula como sqrt(N).
% ============================================
cuadrante_valido(Tablero, Fila, Columna, Valor):-
    length(Tablero, N),
    B is round(sqrt(N)),
    Fila_inicio is ((Fila -1) // B)* B + 1,
    Columna_inicio is ((Columna -1) // B ) * B + 1,
    Fila_fin is Fila_inicio + B - 1,
    Columna_fin is Columna_inicio + B - 1,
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

hay_ceros(Tablero) :-
    member(Fila, Tablero),
    member(0, Fila).

buscar_celda_vacia(Tablero, Fila, Col) :-
    nth1(Fila, Tablero, FilaLista),
    nth1(Col, FilaLista, 0).

reemplazar_en_fila([_|Cola], 1, Valor, [Valor|Cola]).
reemplazar_en_fila([Cabeza|Cola], Col, Valor, [Cabeza|NuevaCola]) :-
    Col > 1,
    Col1 is Col - 1,
    reemplazar_en_fila(Cola, Col1, Valor, NuevaCola).
    
reemplazar([Fila|Resto], 1, Columna, Valor, [NuevaFila|Resto]) :-
    reemplazar_en_fila(Fila, Columna, Valor, NuevaFila).
reemplazar([Fila|Resto], FilaIdx, Columna, Valor, [Fila|NuevoResto]) :-
    FilaIdx > 1,
    NFila is FilaIdx - 1,
    reemplazar(Resto, NFila, Columna, Valor, NuevoResto).

% ============================================
% resolver_puro/2: Solucionador 4x4 por backtracking
% ============================================
% Este predicado recibe un tablero con ceros y devuelve el tablero resuelto.
% Estrategia: busca la primera celda vacía, prueba valores del 1 al 4,
% verifica si son válidos con jugada_valida/4, los coloca con reemplazar/5
% y sigue recursivamente. Si en algún momento no hay valores válidos,
% Prolog retrocede automáticamente (backtracking) y prueba otra combinación.
% Termina cuando no encuentra más ceros en el tabero, es decir, cuando el tablero está resuelto.
% ============================================
resolver_puro(Tablero, Tablero) :-
    \+ hay_ceros(Tablero).
resolver_puro(Tablero, TableroResuelto) :-
    hay_ceros(Tablero),
    buscar_celda_vacia(Tablero, Fila, Col),
    between(1, 4, Valor),
    jugada_valida(Tablero, Fila, Col, Valor),
    reemplazar(Tablero, Fila, Col, Valor, NuevoTablero),
    resolver_puro(NuevoTablero, TableroResuelto).

% ================================================
% resolver_clpfd/2: Solucionador 9x9
% ================================================
resolver_clpfd(Tablero, TableroResuelto) :-
    append(Tablero, Vars),
    Vars ins 1..9,
    maplist(all_distinct, Tablero),
    label(Vars),
    TableroResuelto = Tablero.
    