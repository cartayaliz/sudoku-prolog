:- consult('logica.pl').
:- consult('interfaz.pl').
:- encoding(utf8).

iniciar_partida:-
    tablero_9x9_facil(T),
    resolver_clpfd(T, Solucion),
    get_time(Tiempo),
    partida(T, T, Solucion, Tiempo, 3, 3, 1).

partida(T1, T2, TableroSolucion, TiempoInicio, Err1, Err2, Turno):-
    (   \+ hay_ceros(T1)
    ->  nl, write('¡Felicidades! El JUGADOR 1 ha resuelto el Sudoku y gana.'), nl
    ;   \+ hay_ceros(T2)
    ->  nl, write('¡Felicidades! El JUGADOR 2 ha resuelto el Sudoku y gana.'), nl
    ;   Err1 =< 0
    ->  nl, write('Jugador 1 se quedó sin vidas. ¡Gana el JUGADOR 2!'), nl
    ;   Err2 =< 0
    ->  nl, write('Jugador 2 se quedó sin vidas. ¡Gana el JUGADOR 1!'), nl
    
    ;   Turno == 1
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 1 ---'), nl,
        imprimir_tablero(T1),
        write('Vidas: '), write(Err1), nl,
        pedir_jugada(T1, Fila, Col, Valor),
        (   \+ rango_valido_9(Fila, Col, Valor)
        ->  nl, write('Entrada invalida.'), nl,
            partida(T1, T2, TableroSolucion, TiempoInicio, Err1, Err2, 2) 
        ;   nth1(Fila, T1, FilaLista),
            nth1(Col, FilaLista, CeldaActual),
            (   CeldaActual \= 0
            ->  nl, write('Esa celda ya está ocupada.'), nl,
                partida(T1, T2, TableroSolucion, TiempoInicio, Err1, Err2, 2)
            ;   nth1(Fila, TableroSolucion, FilaSol),
                nth1(Col, FilaSol, ValorCorrecto),
                (   Valor == ValorCorrecto
                ->  nl, write('¡Correcto!'), nl,
                    reemplazar(T1, Fila, Col, Valor, NuevoT1), 
                    partida(NuevoT1, T2, TableroSolucion, TiempoInicio, Err1, Err2, 2)
                ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                    explicar_jugada(T1, Fila, Col, Valor), nl,
                    N_Err1 is Err1 - 1,
                    partida(T1, T2, TableroSolucion, TiempoInicio, N_Err1, Err2, 2)
                )
            )
        )

    ;   Turno == 2
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 2 ---'), nl,
        imprimir_tablero(T2),
        write('Vidas: '), write(Err2), nl,
        pedir_jugada(T2, Fila, Col, Valor),
        (   \+ rango_valido_9(Fila, Col, Valor)
        ->  nl, write('Entrada invalida.'), nl,
            partida(T1, T2, TableroSolucion, TiempoInicio, Err1, Err2, 1) 
        ;   nth1(Fila, T2, FilaLista),
            nth1(Col, FilaLista, CeldaActual),
            (   CeldaActual \= 0
            ->  nl, write('Esa celda ya está ocupada.'), nl,
                partida(T1, T2, TableroSolucion, TiempoInicio, Err1, Err2, 1)
            ;   nth1(Fila, TableroSolucion, FilaSol),
                nth1(Col, FilaSol, ValorCorrecto),
                (   Valor == ValorCorrecto
                ->  nl, write('¡Correcto!'), nl,
                    reemplazar(T2, Fila, Col, Valor, NuevoT2), 
                    partida(T1, NuevoT2, TableroSolucion, TiempoInicio, Err1, Err2, 1)
                ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                    explicar_jugada(T2, Fila, Col, Valor), nl,
                    N_Err2 is Err2 - 1,
                    partida(T1, T2, TableroSolucion, TiempoInicio, Err1, N_Err2, 1)
                )
            )
        )
    ).