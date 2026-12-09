% ===================================================
% tutor.pl - Funciones para modo Solitario
% ===================================================
:- consult('logica.pl').
:- consult('interfaz.pl').
:- consult('tests.pl').
:- encoding(utf8).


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
        menu_solitario,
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
            (   length(Tablero, Tamano),
                \+ rango_valido(Tamano, Fila, Col, Valor)
            ->  nl, write('Entrada invalida. Fila, columna y valor deben ser enteros entre 1 y '), write(Tamano),write('.'), nl,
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



iniciar_juego_solitario(Tamano, Huecos, _) :-
    get_time(TiempoActual),
    Semilla is round(TiempoActual * 1000),
    set_random(seed(Semilla)),

    (
        Tamano =:= 4
    ->
        generar_sudoku_4x4(
            Huecos,
            T_Final,
            Solucion
        )

    ;
        Huecos == 0
    ->
        tablero_9x9_facil(T),
        transformar_tablero_azar(T, T_Trans),
        resolver_clpfd(T_Trans, Solucion),
        T_Final = T_Trans

    ;
        generar_sudoku(Huecos, T_Final, Solucion)
    ),

    get_time(Tiempo),

    jugar(estado(T_Final, Solucion, 3, Tiempo)).