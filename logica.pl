% ============================================
% logica.pl - Lógica de validación de Sudoku
% ============================================
% :- consult('tests.pl').
:- use_module(library(clpfd)).
:- encoding(utf8).

% Calcula el tamaño del tablero y del subcuadrante.
imprimir_tablero(Tablero) :-
    nl,                                         % Salto de línea inicial para separar en consola.
    length(Tablero, N),                         % N = cantidad de filas/columnas (4 en 4x4, 9 en 9x9).
    TamBloque is integer(sqrt(N)),              % Tamaño del bloque interno (2 en 4x4, 3 en 9x9).
    imprimir_filas(Tablero, 1, TamBloque, N).   % Inicia el recorrido desde la fila 1.

% Caso base: cuando no quedan más filas por imprimir, termina.
imprimir_filas([], _, _, _).

% Recorre una fila (NFila) y decide si toca dibujar una línea horizontal debajo.
imprimir_filas([Fila | Resto], NFila, TamBloque, N) :-
    imprimir_fila(Fila, 1, TamBloque, N),       % Imprime todos los valores de esta fila (desde col 1).
    (   0 is NFila mod TamBloque, NFila < N     % ¿Terminó un bloque vertical y no es la última fila?
    ->  imprimir_linea(1, TamBloque, N), nl     % Dibuja el separador horizontal (ej. ------+------).
    ;   true                                    % Si no toca separador, no hace nada extra.
    ),
    SiguienteFila is NFila + 1,                 % Avanza al índice de la siguiente fila.
    imprimir_filas(Resto, SiguienteFila, TamBloque, N).

% Caso base de fila: cuando se terminan las celdas de la fila, hace salto de línea.
imprimir_fila([], _, _, _) :- nl.

% Imprime cada celda y agrega '|' al cerrar un bloque horizontal.
imprimir_fila([Cabeza | Cola], NCol, TamBloque, N) :-
    ( Cabeza == 0 -> write(' * ') ; write(' '), write(Cabeza), write(' ') ), % 0 se muestra como '*'.
    ( 0 is NCol mod TamBloque, NCol < N -> write('|') ; true ), % Separador vertical cada TamBloque cols.
    SiguienteCol is NCol + 1,                   % Avanza a la siguiente columna.
    imprimir_fila(Cola, SiguienteCol, TamBloque, N).

% Caso base de línea horizontal: si NCol supera N, corta con cut (!) para no retroceder.
imprimir_linea(NCol, _, N) :- NCol > N, !.

% Dibuja un tramo ('---') por columna y '+' al cerrar cada bloque.
imprimir_linea(NCol, TamBloque, N) :-
    write('---'),                                % Cada celda ocupa 3 caracteres de ancho.
    ( 0 is NCol mod TamBloque, NCol < N -> write('+') ; true ), % Cruce de cuadrícula entre bloques.
    SiguienteCol is NCol + 1,
    imprimir_linea(SiguienteCol, TamBloque, N).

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
    write('1. Colocar número'), nl,
    write('2. Pedir pista'), nl,
    write('3. Salir'), nl,
    write('Elige una opción (1-3): ').

explicar_jugada(Tablero, Fila, Columna, Valor):-
    (   \+ fila_valida(Tablero, Fila, Valor)
    -> nl, write('El número elegido ya se encuentra en esa fila'), nl
    ;   \+ columna_valida(Tablero, Columna, Valor)
    -> nl,  write('El número elegido ya se encuentra en esa columna'), nl
    ;   \+ cuadrante_valido(Tablero, Fila, Columna, Valor)
    -> nl, write('El número elegido ya se encuentra en ese cuadrante'), nl
    ;  nl, write('Jugada inválida por otras razones'), nl
    ).


jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio)):- 
    %  Imprimir el tablero
    imprimir_tablero(Tablero), nl,
    % Mostrar cuántos errores quedan
    write('Vidas restantes: '), write(Errores), nl,
    %  Comprobar si el juego terminó (victoria o derrota)
    (   \+ hay_ceros(Tablero)
    -> nl, write('¡Felicidades, has resuelto el Sudoku!'), nl,
        mostrar_tiempo(TiempoInicio)
    ;   Errores =< 0
    ->  nl, write('¡Juego terminado! Te has quedado sin vidas.'), nl
    ;   %  Si el juego sigue, pedir la jugada
        mostrar_menu,
        read_line_to_string(current_input, SOpcion),
        (   number_string(Opcion, SOpcion) 
        ->  true 
        ;   Opcion = -1 
        ),
        (   Opcion == 3
        ->  write('Partida finalizada por el usuario.'), nl,
            mostrar_tiempo(TiempoInicio)
        ;   Opcion == 2
        ->  (   aplicar_pista(Tablero, NuevoTablero)
            ->  nl, write('Pista aplicada!'), nl,
                jugar(estado(NuevoTablero, TableroSolucion, Errores, TiempoInicio))
            ;   nl, write('No hay celdas con un unico candidato disponible en este momento.'), nl,
                jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
            )
        ;   Opcion == 1
        ->  pedir_jugada(Tablero, Fila, Col, Valor),
            % Validar
            (   \+ rango_valido_9(Fila, Col, Valor)
            ->  nl, write('Entrada invalida. Fila, columna y valor deben ser enteros entre 1 y 9.'), nl,
                jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
            ;   % Si la celda ya tiene un número, no se puede cambiar
                nth1(Fila, Tablero, FilaLista),
                nth1(Col, FilaLista, CeldaActual),
                (   CeldaActual \= 0
                ->  nl,write('Esa celda ya está ocupada.'), nl,
                    jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
                ;   % Comprobar si el valor es el correcto según el tablero solución
                    nth1(Fila, TableroSolucion, FilaSol),
                    nth1(Col, FilaSol, ValorCorrecto),
                    (   Valor == ValorCorrecto
                    ->  nl, write('¡Correcto!'), nl,
                        reemplazar(Tablero, Fila, Col, Valor, NuevoTablero),
                        jugar(estado(NuevoTablero, TableroSolucion, Errores, TiempoInicio))
                    ;  nl, write('Incorrecto. Pierdes una vida.'), nl,
                        explicar_jugada(Tablero, Fila, Col, Valor), nl,
                        NuevosErrores is Errores - 1,
                        jugar(estado(Tablero, TableroSolucion, NuevosErrores, TiempoInicio))
                    )
                )
            )
        ;  nl, write('Opcion invalida.'), nl,
            jugar(estado(Tablero, TableroSolucion, Errores, TiempoInicio))
        )
    ).

iniciar_juego :-
    tablero_9x9_facil(T),
    resolver_clpfd(T,TableroSolucion), 
    get_time(Tiempo),
    jugar(estado(T, TableroSolucion, 3,Tiempo)).
    
    
    
