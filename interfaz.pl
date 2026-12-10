% =================================================
% interfaz.pl Funciones y menús de visualización
% =================================================
:- encoding(utf8).
:- consult('logica.pl').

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

menu_solitario :-
    nl,
    write('--- Menú ---'), nl,
    write('1. 🔢 Colocar número'), nl,
    write('2. 💡 Pedir pista '), nl,
    write('3. 🚪 Salir '), nl,
    write('Elige una opción (1-3): ').


pedir_jugada(Tablero, Fila, Col, Valor) :-
    length(Tablero, N),

    format('Ingresa fila (1-~w): ', [N]),
    flush_output,
    read_line_to_string(current_input, S1),

    (number_string(Fila, S1) -> true ; Fila = -1),

    format('Ingresa columna (1-~w): ', [N]),
    flush_output,
    read_line_to_string(current_input, S2),

    (number_string(Col, S2) -> true ; Col = -1),

    format('Ingresa valor (1-~w): ', [N]),
    flush_output,
    read_line_to_string(current_input, S3),

    (number_string(Valor, S3) -> true ; Valor = -1).

explicar_jugada(Tablero, Fila, Columna, Valor):-
    (   \+ fila_valida(Tablero, Fila, Valor)
    -> nl, write('El número elegido ya se encuentra en esa fila'), nl
    ;   \+ columna_valida(Tablero, Columna, Valor)
    -> nl,  write('El número elegido ya se encuentra en esa columna'), nl
    ;   \+ cuadrante_valido(Tablero, Fila, Columna, Valor)
    -> nl, write('El número elegido ya se encuentra en ese cuadrante'), nl
    ;  nl, write('Jugada inválida por otras razones'), nl
    ).

limpiar_pantalla :-
    nl, nl, nl, nl, nl, nl, nl, nl, nl, nl,
    nl, nl, nl, nl, nl, nl, nl, nl, nl, nl,
    nl, nl, nl, nl, nl, nl, nl, nl, nl, nl.

menu_versus:-
    nl,
    write('--- Menú ---'), nl,
    write('1. 🔢 Colocar número'), nl,
    write('2. 🚪 Salir '), nl,
    write('Elige una opción (1-2): ').


menu_principal :-
    nl, 
    write('=============================='), nl,
    write('   🔢 SUDOKU: MODOS DE JUEGO  '), nl,
    write('=============================='), nl,
    write('  1. 👤 Solitario'), nl,
    write('  2. 🆚  1 vs 1'), nl,
    write('  3. ⏰  Speed Sudoku'), nl,
    write('  4. 🚪 Salir del juego'), nl,
    write('------------------------------'), nl,
    write('Elige una opción (1-4): '),
    read_line_to_string(current_input, SOpcion),
    (   number_string(Opcion, SOpcion) -> true ; Opcion = -1 ),
    (   Opcion == 1 ->
        preguntar_tamano_solitario(Tamano, Huecos),
        iniciar_juego_solitario(Tamano, Huecos, 0),
        menu_principal
    ;   Opcion == 2 ->
        preguntar_dificultad(Huecos, TiempoLimite),
        iniciar_partida(Huecos, TiempoLimite),
        menu_principal
    ;   Opcion == 3 ->
        preguntar_dificultad(Huecos, TiempoLimite),
        iniciar_speed(Huecos, TiempoLimite),
        menu_principal
    ;   Opcion == 4 ->
        nl, write('Hasta luego!'), nl,
        halt
    ;   nl, write('Opcion no valida.'), nl,
        menu_principal
    ).

% ============================================
% SELECCIÓN DEL TAMAÑO DEL SUDOKU
% ============================================

preguntar_tamano_solitario(Tamano, Huecos) :-
    nl,
    write('Selecciona el tamaño del Sudoku:'), nl,
    write('1. Sudoku 4x4'), nl,
    write('2. Sudoku 9x9'), nl,
    write('Opcion: '),
    read_line_to_string(current_input, Entrada),

    (   Entrada == "1"
    ->  Tamano = 4,
        menu_dificultad_4x4(Huecos)

    ;   Entrada == "2"
    ->  Tamano = 9,
        preguntar_dificultad(Huecos, _)

    ;   write('Opcion invalida.'), nl,
        preguntar_tamano_solitario(Tamano, Huecos)
    ).

% Da al usuario la posibilidad de elegir la dificultad del Sudoku 4x4
menu_dificultad_4x4(Huecos) :-
    nl,
    write('Dificultad Sudoku 4x4:'), nl,
    write('1. Principiante'), nl,
    write('2. Medio'), nl,
    write('3. Dificil'), nl,
    write('4. 🚪 Salir'), nl,
    write('Opcion: '),

    read_line_to_string(current_input, Entrada),

    (   Entrada == "1"
    ->  Huecos = 4

    ;   Entrada == "2"
    ->  Huecos = 6

    ;   Entrada == "3"
    ->  Huecos = 8

    ;   Entrada == "4"
    ->  menu_principal,
        !

    ;   write('Opcion invalida.'), nl,
        menu_dificultad_4x4(Huecos)
    ).

% Pregunta al usuario si quiere elegir dificultad
preguntar_dificultad(Huecos, TiempoLimite) :-
    nl, write('¿Quieres elegir la dificultad del Sudoku? (s/n): '), flush_output,
    read_line_to_string(current_input, Respuesta),
    (   (Respuesta == "s" ; Respuesta == "S" ; Respuesta == "si" ; Respuesta == "Si")
    ->  menu_dificultad(Huecos, TiempoLimite)
    ;   Huecos = 0, TiempoLimite = 360    % 0 significa que usaremos simetrías
    ).

menu_dificultad(Huecos, TiempoLimite):-
    nl,
    write('=============================='), nl,
    write('   Elige la dificultad '), nl,
    write('=============================='), nl,
    write('  1. Principiante '), nl,
    write('  2. Medio '), nl,
    write('  3. Díficil '), nl,
    write('  4. 🚪 Salir '), nl,
    write('------------------------------'), nl,
    write('Elige una opción (1-4): '),
    read_line_to_string(current_input, SOpcion),
    (   number_string(Opcion, SOpcion) -> true ; Opcion = -1 ),
    (   Opcion == 1 -> 
        Huecos = 20, TiempoLimite = 180 
    ;   Opcion == 2 -> 
        Huecos = 30, TiempoLimite = 300 
    ;   Opcion == 3 -> 
        Huecos = 45, TiempoLimite = 480 
    ;   Opcion == 4 ->  
        menu_principal,
        !
    ;   nl, write('Opcion no valida.'), nl,
        menu_dificultad(Huecos, TiempoLimite)
    ).