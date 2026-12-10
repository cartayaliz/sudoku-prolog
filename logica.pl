% ============================================
% logica.pl - Lógica de validación de Sudoku
% ============================================
% :- consult('tests.pl').
:- use_module(library(clpfd)).

% ============================================
% VALIDACIONES FILA COLUMNA CUADRANTE JUGADA
% ============================================

fila_valida(Tablero, Fila, Valor):-
    nth1(Fila, Tablero, FilaLista),
    \+ member(Valor, FilaLista).   

columna_valida(Tablero, Columna, Valor):-
    maplist(nth1(Columna), Tablero, ColumnaLista),
    \+ member(Valor, ColumnaLista). 

% ============================================
% cuadrante_valido/4: valida el bloque de una celda.
% Funciona para tableros 4x4 (bloques 2x2) y 9x9 (bloques 3x3)
% porque el tamano del bloque se calcula con sqrt(N).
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

% ============================================
% VALIDACION GENERAL DEL TABLERO
% ============================================

tablero_valido(Tablero) :-
    is_list(Tablero),
    length(Tablero, N),
    memberchk(N, [4, 9]),
    validar_dimensiones(Tablero, N),
    validar_rango_tablero(Tablero, N),
    validar_celdas_fijas(Tablero).

% Comprueba que todas las filas tengan N elementos.
validar_dimensiones(Tablero, N) :-
    forall(
        member(Fila, Tablero),
        (is_list(Fila), length(Fila, N))
    ).

% Comprueba que los valores sean enteros entre 0 y N.
% El 0 representa una casilla vacia.
validar_rango_tablero(Tablero, N) :-
    forall(
        (member(Fila, Tablero), member(Valor, Fila)),
        (integer(Valor), between(0, N, Valor))
    ).

% Comprueba que los numeros ya colocados no se repitan.
% Reutiliza jugada_valida/4 para revisar filas, columnas y bloques.
validar_celdas_fijas(Tablero) :-
    forall(
        (nth1(Fila, Tablero, FilaActual),
         nth1(Columna, FilaActual, Valor),
         Valor =\= 0),
        (reemplazar(Tablero, Fila, Columna, 0, TableroTemporal),
         jugada_valida(TableroTemporal, Fila, Columna, Valor))
    ).

hay_ceros(Tablero) :-
    member(Fila, Tablero),
    member(0, Fila).

buscar_celda_vacia(Tablero, Fila, Col) :-
    nth1(Fila, Tablero, FilaLista),
    nth1(Col, FilaLista, 0),
    !.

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
% Termina cuando no encuentra mas ceros en el tabero, es decir, cuando el tablero está resuelto.
% ============================================
resolver_puro(Tablero, TableroResuelto) :-
    length(Tablero, 4),
    tablero_valido(Tablero),
    resolver_puro_aux(Tablero, TableroResuelto).

resolver_puro_aux(Tablero, Tablero) :-
    \+ buscar_celda_vacia(Tablero, _, _),
    tablero_valido(Tablero),
    !.

resolver_puro_aux(Tablero, TableroResuelto) :-
    buscar_celda_vacia(Tablero, Fila, Col),
    between(1, 4, Valor),
    jugada_valida(Tablero, Fila, Col, Valor),
    reemplazar(Tablero, Fila, Col, Valor, NuevoTablero),
    resolver_puro_aux(NuevoTablero, TableroResuelto).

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
    length(Tablero, 9),
    tablero_valido(Tablero),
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
    length(Tablero, N),
    findall(Valor,
            (between(1, N, Valor),
            jugada_valida(Tablero, Fila, Col, Valor)),
            Lista).

aplicar_pista(Tablero, NuevoTablero) :-
    nth1(Fila, Tablero, FilaActual),
    nth1(Col, FilaActual, 0),                % La celda está vacía
    candidatos(Tablero, Fila, Col, Lista),   % Obtenemos la lista de candidatos
    length(Lista, 1),                        % Verificamos que tenga longitud 1
    Lista = [Valor],                         % Extraemos el valor 
    reemplazar(Tablero, Fila, Col, Valor, NuevoTablero).

% predicado implementado y probado, pero actualmente no integrado en la interfaz ni utilizado por otro modulo.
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

rango_valido(Tamano, Fila, Col, Valor) :-
    integer(Fila), between(1, Tamano, Fila),
    integer(Col), between(1, Tamano, Col),
    integer(Valor), between(1, Tamano, Valor).

rango_valido_9(Fila, Col, Valor) :-
    rango_valido(9, Fila, Col, Valor).

mostrar_tiempo(TiempoInicio) :-
    get_time(TiempoFin),
    TiempoTotal is TiempoFin - TiempoInicio,
    format('Tiempo transcurrido: ~2f segundos~n', [TiempoTotal]).

% ============================================
% SIMETRÍAS DE TABLEROS  
% ============================================

% 1. Identidad 

% Devuelve el tablero exactamente igual.
simetria(1, T, T).

% 2. Reflejo Horizontal (invertir el orden de las filas)

% La fila 9 pasa a ser la 1, la 8 pasa a ser la 2.
simetria(2, T, R) :- reverse(T, R).

% 3. Reflejo Vertical (invertir cada fila)
% El número de la columna 9 pasa a la 1.
simetria(3, T, R) :- maplist(reverse, T, R).

% 4. Transposición 

% Intercambia filas por columnas. Lo que antes era la fila 1, ahora es la columna 1.
simetria(4, T, R) :- transponer(T, R).

% 5. Rotación 90° (Transponer y reflejar horizontal)

% Primero transpone (intercambia filas y columnas), y luego invierte el orden de las nuevas filas.
% Es como girar la hoja de papel 90 grados hacia la derecha (en el sentido de las agujas del reloj). 
% El número que estaba arriba a la izquierda, ahora estará arriba a la derecha.
simetria(5, T, R) :- 
    transponer(T, Trans), 
    reverse(Trans, R).

% 6. Rotación 180° (Reflejo horizontal y vertical)

% Es como girar la hoja de papel exactamente al revés, como si la voltearas para ver la parte de atrás.
simetria(6, T, R) :- 
    reverse(T, RevH), 
    maplist(reverse, RevH, R).

% 7. Rotación 270° (Transponer y reflejar vertical)

% Transpone el tablero y luego invierte los elementos de cada fila.
% Es girar la hoja 90 grados hacia la izquierda (en sentido contrario a las agujas del reloj).
simetria(7, T, R) :- 
    transponer(T, Trans), 
    maplist(reverse, Trans, R).

% 8. Antitransposición (Reflejo horizontal y luego transponer)

% Invierte el orden de las filas y luego transpone.
simetria(8, T, R) :- 
    reverse(T, RevH), 
    transponer(RevH, R).

% Si aplico una transformación de un tablero puedo generar 8
% pero si aplico mas de una, obtengo mas tableros diferentes.

% Caso base: si N es 0 paramos
transformaciones_aleatorias(T, 0, T).

% Caso recursivo: si N > 0, hacemos una transformación al azar, luego pedimos N-1 mas.
transformaciones_aleatorias(T, N, R) :-
    N > 0,
    random_between(1, 8, Opcion),       % Elegimos una transformación al azar del 1 al 8
    simetria(Opcion, T, T1),            % La aplicamos al tablero
    N1 is N - 1,                        % Reducimos el contador
    transformaciones_aleatorias(T1, N1, R). % Llamada recursiva con el tablero transformado y N-1

% Elige un número al azar entre 1 y 8 de transformaciones
transformar_tablero_azar(T, R) :-
    random_between(1, 8, N),
    transformaciones_aleatorias(T, N, R).

% ============================================
% GENERADOR DE SUDOKUS 4x4
% ============================================
generar_sudoku_4x4(CantidadAOcultar, TableroJugable, Solucion) :-
    solucion_base_4x4(Base),
    transformar_tablero_azar(Base, Completo),
    ocultar_celdas(Completo, CantidadAOcultar, TableroJugable),
    resolver_puro(TableroJugable, Solucion).


% ============================================
% GENERADOR ALEATORIO DE SUDOKUS 9x9
% ============================================

% Crea un tablero 9x9 vacío (todo ceros)
tablero_vacio(T) :-
    Fila = [0,0,0,0,0,0,0,0,0],
    T = [Fila,Fila,Fila,Fila,Fila,Fila,Fila,Fila,Fila].

% Genera una solución aleatoria con límite de tiempo
generar_solucion_aleatoria(Solucion) :-
    % Intenta generar la solución en 2 segundos
    (catch(call_with_time_limit(2, generar_solucion_aux(Solucion)), _, fail)
    ->  true
    ;  generar_solucion_aleatoria(Solucion)
    % Si falla o expira el tiempo, reintenta con una nueva semilla (y así recursivamente)
    ).

% Genera un Sudoku completo a partir de un tablero vacío
generar_solucion_aux(Solucion) :-
    tablero_vacio(TVacio),
    random_between(1, 9, F),
    random_between(1, 9, C),
    random_between(1, 9, V),
    reemplazar(TVacio, F, C, V, TVSembrado),
    resolver_clpfd(TVSembrado, Solucion).

% Toma los primeros N elementos de una lista
tomar_primeras(0, _, []) :- !.
tomar_primeras(N, [X|Xs], [X|Ys]) :- 
    N > 0, 
    N1 is N - 1, 
    tomar_primeras(N1, Xs, Ys).

% Aplica los ceros a una lista de coordenadas
hacer_cero(T, [], T).
hacer_cero(T, [F-C|Resto], R) :-
    reemplazar(T, F, C, 0, T1),
    hacer_cero(T1, Resto, R).

% Oculta un número específico de celdas de forma aleatoria

ocultar_celdas(Tablero, CantidadAOcultar, TableroJugable):-
    % Comprobar que la cantidad sea un entero no negativo
    integer(CantidadAOcultar),
    CantidadAOcultar >= 0,

    % Obtener todas las coordenadas de celdas con números
    findall(F-C, (nth1(F, Tablero, Fila), nth1(C, Fila, V), V \= 0), Celdas),

    % Barajar esas coordenadas al azar
    random_permutation(Celdas, CeldasBarajadas),

    % Calcular el total de celdas barajadas
    length(CeldasBarajadas, Total),

    (   CantidadAOcultar > Total
    ->  N is Total
    ;   N is CantidadAOcultar
    ),

    tomar_primeras(N, CeldasBarajadas, CeldasAOcultar),

    % Reemplazar esas celdas por 0
    hacer_cero(Tablero, CeldasAOcultar, TableroJugable).


% Genera un Sudoku jugable (con huecos) y su solución
generar_sudoku(CantidadAOcultar, TableroJugable, Solucion) :-
    generar_solucion_aleatoria(Solucion),
    ocultar_celdas(Solucion, CantidadAOcultar, TableroJugable).


