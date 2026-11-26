% ============================================
% logica.pl - Lógica de validación de Sudoku
% ============================================
% :- consult('tests.pl').
:- use_module(library(clpfd)).
:- encoding(utf8).

% Caso base, lista vacía
imprimir_fila([]) :- nl.
imprimir_fila([Cabeza | Cola]):-
    (
        Cabeza == 0
        -> write(' '),write('*'),  write(' ')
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
    

extraer_primera_columna([], [], []). % Caso base
extraer_primera_columna([[Cabeza|RestoFila]|RestoFilas], [Cabeza|Col], [RestoFila|RestoFilasSinCol]) :-
    extraer_primera_columna(RestoFilas, Col, RestoFilasSinCol).

transponer([], []).
transponer([[]|_], []) :- !.
transponer(Tablero, [Col|Resto]) :-
    extraer_primera_columna(Tablero, Col, RestoFilas),
    transponer(RestoFilas, Resto).

columnas_distintas(Tablero):-
     transponer(Tablero, Columnas),
    maplist(all_distinct, Columnas).


bloques_distintos([]).
bloques_distintos([F1, F2, F3 | Resto]) :-  
    % Primer bloque (columnas 1-3)
    length(Bloque1_F1, 3), append(Bloque1_F1, Resto_F1, F1),
    length(Bloque1_F2, 3), append(Bloque1_F2, Resto_F2, F2),
    length(Bloque1_F3, 3), append(Bloque1_F3, Resto_F3, F3),
    append([Bloque1_F1, Bloque1_F2, Bloque1_F3], Bloque1), 
    all_distinct(Bloque1), 
    
    % Segundo bloque (columnas 4-6)
    length(Bloque2_F1, 3), append(Bloque2_F1, Bloque3_F1, Resto_F1),
    length(Bloque2_F2, 3), append(Bloque2_F2, Bloque3_F2, Resto_F2),
    length(Bloque2_F3, 3), append(Bloque2_F3, Bloque3_F3, Resto_F3),
    append([Bloque2_F1, Bloque2_F2, Bloque2_F3], Bloque2),
    all_distinct(Bloque2),
    
    % Tercer bloque (columnas 7-9)
    append([Bloque3_F1, Bloque3_F2, Bloque3_F3], Bloque3),
    all_distinct(Bloque3),
    
    % Llamada recursiva con las siguientes 3 filas
    bloques_distintos(Resto).
    
convertir_celda(0, _). 
convertir_celda(N, N) :- N \= 0.

convertir_ceros([], []).
convertir_ceros([Fila|Resto], [NuevaFila|NuevoResto]) :-
    maplist(convertir_celda, Fila, NuevaFila),
    convertir_ceros(Resto, NuevoResto).
% ================================================
% resolver_clpfd/2: Solucionador 9x9
% ================================================
resolver_clpfd(Tablero, TableroResuelto) :-
    convertir_ceros(Tablero, TableroVariables),
    append(TableroVariables, Vars),
    Vars ins 1..9,
    maplist(all_distinct, TableroVariables),
    columnas_distintas(TableroVariables),
    bloques_distintos(TableroVariables),
     labeling([ff], Vars),
    TableroResuelto = TableroVariables.
    
candidatos(Tablero, Fila, Col, Lista) :-
    %  Asegurarnos de que la celda está vacía (es un 0)
    nth1(Fila, Tablero, FilaActual),
    nth1(Col, FilaActual, 0),
    
    % Encontrar todos los valores que pasan la validación
    findall(Valor,
            (between(1, 9, Valor),
             jugada_valida(Tablero, Fila, Col, Valor)),
            Lista).

aplicar_pista(Tablero, NuevoTablero) :-
    nth1(Fila, Tablero, FilaActual),
    nth1(Col, FilaActual, 0),                % La celda está vacía
    candidatos(Tablero, Fila, Col, Lista),   % Obtenemos la lista de candidatos
    length(Lista, 1),                        % Verificamos que tenga longitud 1
    Lista = [Valor],                         % Extraemos el valor 
    reemplazar(Tablero, Fila, Col, Valor, NuevoTablero).

auto_completar(Tablero, TableroFinal) :-
    (   aplicar_pista(Tablero, NuevoTablero)  % Si encuentra una pista
    ->  auto_completar(NuevoTablero, TableroFinal) % sigue buscando
    ;   TableroFinal = Tablero               % Si ya no hay pistas, termina
    ).

medir_tiempo(T4, T9):-
    get_time(Inicio4),
    resolver_puro(T4, _),
    get_time(Fin4),
    Tiempo4 is Fin4 - Inicio4,
    write('Tiempo resolver_puro (4x4): '), write(Tiempo4), write(' segundos'), nl,

    get_time(Inicio9),
    resolver_clpfd(T9, _),
    get_time(Fin9),
    Tiempo9 is Fin9 - Inicio9,
    write('Tiempo resolver_clpfd (9x9): '), write(Tiempo9), write(' segundos'), nl.

pedir_jugada(_Tablero, Fila, Col, Valor) :-
    write('Ingresa fila (1-9): '), flush_output,
    read_line_to_string(current_input, S1),
    ( number_string(Fila, S1) -> true ; Fila = -1 ),
    write('Ingresa columna (1-9): '), flush_output,
    read_line_to_string(current_input, S2),
    ( number_string(Col, S2) -> true ; Col = -1 ),
    write('Ingresa valor (1-9): '), flush_output,
    read_line_to_string(current_input, S3),
    ( number_string(Valor, S3) -> true ; Valor = -1 ).

rango_valido_9(Fila, Col, Valor) :-
    integer(Fila), between(1, 9, Fila),
    integer(Col), between(1, 9, Col),
    integer(Valor), between(1, 9, Valor).

mostrar_tiempo(TiempoInicio) :-
    get_time(TiempoFin),
    TiempoTotal is TiempoFin - TiempoInicio,
    format('Tiempo transcurrido: ~2f segundos~n', [TiempoTotal]).

mostrar_menu :-
    nl,
    write('--- Menu ---'), nl,
    write('1. Colocar numero'), nl,
    write('2. Pedir pista'), nl,
    write('3. Salir'), nl,
    write('Elige una opción (1-3): ').

jugar(estado(Tablero,TableroSolucion, Errores, TiempoInicio)):-
    %  Imprimir el tablero
    imprimir_tablero(Tablero),
    % Mostrar cuántos errores quedan
    write('Errores restantes: '), write(Errores), nl,
    %  Comprobar si el juego terminó (victoria o derrota)
    ( \+ hay_ceros(Tablero)
    ->  write('¡Felicidades, has resuelto el Sudoku!'), nl,
        mostrar_tiempo(TiempoInicio)
    ;   Errores =< 0
    ->  write('¡Juego terminado! Te has quedado sin errores.'), nl
    ;   %  Si el juego sigue, pedir la jugada
        mostrar_menu,
        read_line_to_string(current_input, SOpcion),
        ( number_string(Opcion, SOpcion) -> true ; Opcion = -1 ),
        (Opcion == 3
        ->  write('Partida finalizada por el usuario.'), nl,
            mostrar_tiempo(TiempoInicio)
        ; Opcion == 2
        ->    (   aplicar_pista(Tablero, NuevoTablero)
            ->  write('Pista aplicada!'), nl,
                jugar(estado(NuevoTablero, TableroSolucion, Errores, TiempoInicio))
            ;   write('No hay celdas con un unico candidato disponible en este momento.'), nl,
                jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
            )
        ;  Opcion == 1
        -> pedir_jugada(Tablero, Fila, Col, Valor),
                % Validar
            (   \+ rango_valido_9(Fila, Col, Valor)
            ->  write('Entrada invalida. Fila, columna y valor deben ser enteros entre 1 y 9.'), nl,
                jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
                % Si la celda ya tiene un número, no se puede cambiar
            ;   nth1(Fila, Tablero, FilaLista),
                nth1(Col, FilaLista, CeldaActual),
                (   CeldaActual \= 0
                ->  write('Esa celda ya está ocupada.'), nl,
                jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
                ;   % Comprobar si el valor es el correcto según el tablero solución
                    nth1(Fila,TableroSolucion, FilaSol),
                    nth1(Col, FilaSol, ValorCorrecto),
                    (   Valor == ValorCorrecto
                    ->  write('¡Correcto!'), nl,
                        reemplazar(Tablero, Fila, Col, Valor, NuevoTablero),
                        jugar(estado(NuevoTablero,TableroSolucion, Errores, TiempoInicio))
                    ;   write('Incorrecto. Pierdes un error.'), nl,
                        NuevosErrores is Errores - 1,
                        jugar(estado(Tablero, TableroSolucion, NuevosErrores, TiempoInicio))
                    )
                )
            )
        )
       
    ).

iniciar_juego :-
    tablero_9x9_facil(T),
    resolver_clpfd(T,TableroSolucion), 
    get_time(Tiempo),
    jugar(estado(T, TableroSolucion, 3,Tiempo)).
    
    
    
