% ===================================================
% versus.pl - Funciones para modos 1 vs 1 y speed
% ===================================================

:- consult('logica.pl').
:- consult('interfaz.pl').
:- consult('tests.pl').
:- encoding(utf8).
:- use_module(library(random)).

iniciar_partida(Huecos, _):-
    get_time(TiempoActual), Semilla is round(TiempoActual * 1000), set_random(seed(Semilla)),
    (   Huecos == 0 
    ->  tablero_9x9_facil(T),
        transformar_tablero_azar(T, T_Trans), % Aplica N transformaciones
        resolver_clpfd(T_Trans, TableroSolucion),
        T_Final = T_Trans
    ;   generar_sudoku(Huecos, T_Final, TableroSolucion)
    ),
        
    get_time(Tiempo),
    nl, write('Jugador #1, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N1),
    nl, write('Jugador #2, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N2),
    random_between(1, 2, V),
    nl, write('Eligiendo de manera aleatoria quien comienza...'),nl,
    sleep(0.5),
    (   V == 1 
    ->  write('Comienza el jugador: '), write(N1), nl
    ;   write('Comienza el jugador: '), write(N2), nl
    ),
    sleep(1.5),
    partida(T_Final, T_Final, TableroSolucion, Tiempo, N1, N2, 3, 3, V).
     

partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, Turno):-
    %  Condiciones de victoria/derrota
    (   \+ hay_ceros(T1)
    ->  nl, write('¡Felicidades!'), write(N1), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   \+ hay_ceros(T2)
    -> nl, write('¡Felicidades!'), write(N2), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   Err1 =< 0
    ->  nl, write(N1), write(' se quedó sin vidas. ¡Gana '), write(N2), write('!'), nl
    ;   Err2 =< 0
    ->  nl, write(N2), write(' se quedó sin vidas. ¡Gana '), write(N1), write('!'), nl
    
    % Turno del Jugador 1
    ;   Turno == 1
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 1:'), write(N1),write(' ---'), nl,
        imprimir_tablero(T1),
        write('Vidas: '), write(Err1), nl,
        menu_versus,
        read_line_to_string(current_input, SOpcion),
        (   number_string(Opcion, SOpcion) 
        ->  true 
        ;   Opcion = -1 
        ),
        ( Opcion == 1
            -> pedir_jugada(T1, Fila, Col, Valor),
                (   \+ rango_valido_9(Fila, Col, Valor)
                ->  nl, write('Entrada invalida.'), nl,
                    partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 2)  % Pasa turno
                ;   nth1(Fila, T1, FilaLista),
                    nth1(Col, FilaLista, CeldaActual),
                    (   CeldaActual \= 0
                    ->  nl, write('Esa celda ya está ocupada.'), nl,
                        partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 2)
                    ;   nth1(Fila, TableroSolucion, FilaSol),
                        nth1(Col, FilaSol, ValorCorrecto),
                        (   Valor == ValorCorrecto
                        ->  nl, write('¡Correcto!'), nl,
                            sleep(0.5),
                            reemplazar(T1, Fila, Col, Valor, NuevoT1), 
                            partida(NuevoT1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 2)
                        ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                            sleep(0.5),
                            explicar_jugada(T1, Fila, Col, Valor), nl,
                            N_Err1 is Err1 - 1,
                            sleep(1.2),
                            partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, N_Err1, Err2, 2)
                        )
                    )
                )
            ; Opcion == 2
                ->  nl, write(N1), write(' abandona la partida.'), nl,
                    nl, write(N2), write(' gana 🏆 '), nl,
                    sleep(1.5),
                    menu_principal
                ;   nl, write('Opcion invalida. Intenta de nuevo.'), nl,
                    sleep(0.5),
                    partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, 1)
        )   

        
        %  Turno del Jugador 2
    ;   Turno == 2
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 2:'), write(N2),write(' ---'), nl,
        imprimir_tablero(T2),
        write('Vidas: '), write(Err2), nl,
        menu_versus,
        read_line_to_string(current_input, SOpcion),
        (   number_string(Opcion, SOpcion) 
        ->  true 
        ;   Opcion = -1 
        ),
        ( Opcion == 1
            -> pedir_jugada(T2, Fila, Col, Valor),
                (   \+ rango_valido_9(Fila, Col, Valor)
                ->  nl, write('Entrada invalida.'), nl,
                    partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 1) 
                ;   nth1(Fila, T2, FilaLista),
                    nth1(Col, FilaLista, CeldaActual),
                    (   CeldaActual \= 0
                    ->  nl, write('Esa celda ya está ocupada.'), nl,
                        partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 1)
                    ;   nth1(Fila, TableroSolucion, FilaSol),
                        nth1(Col, FilaSol, ValorCorrecto),
                        (   Valor == ValorCorrecto
                        ->  nl, write('¡Correcto!'), nl,
                            sleep(0.5),
                            reemplazar(T2, Fila, Col, Valor, NuevoT2), 
                            partida(T1, NuevoT2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, 1)
                        ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                            sleep(0.5),
                            explicar_jugada(T2, Fila, Col, Valor), nl,
                            N_Err2 is Err2 - 1,
                            sleep(1.2),
                            partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, N_Err2, 1)
                        )
                    )
                )
            ; Opcion == 2
                -> nl, write(N2), write(' abandona la partida.'), nl,
                    nl, write(N1), write(' gana 🏆 '), nl,
                    sleep(1.5),
                    menu_principal
                ;   nl, write('Opcion invalida. Intenta de nuevo.'), nl,
                    sleep(0.5),
                    partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, 2)
        )
        
    ).

iniciar_speed(Huecos, TiempoLimite) :-
    get_time(TiempoActual), Semilla is round(TiempoActual * 1000), set_random(seed(Semilla)),
    (   Huecos == 0 
    ->  tablero_9x9_facil(T),
        transformar_tablero_azar(T, T_Trans), % Aplica N transformaciones
        resolver_clpfd(T_Trans, TableroSolucion),
        T_Final = T_Trans,
        TiempoLimiteFinal = 360 
    ;   generar_sudoku(Huecos, T_Final, TableroSolucion),
        TiempoLimiteFinal = TiempoLimite
    ),
    
    nl, write('Modo Speed: siempre comienza el Jugador 1.'), nl,
    sleep(1.0),
    nl, write('Jugador #1, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N1),
    nl, write('Jugador #2, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N2),
    nl, write('Comienza el jugador: '), write(N1), nl,
    sleep(1.0),
    get_time(TiempoInicio),
    % Turno empieza en 1; JugadasEnRonda cuenta 0 -> 1 -> 2 por ronda completa
    partida_speed(T_Final, T_Final, TableroSolucion, TiempoInicio, TiempoLimiteFinal, N1, N2, 3, 3, 0, 0, 1, 0).

mostrar_tiempo_restante(TiempoInicio, TiempoLimite) :-
    get_time(Ahora),
    Transcurrido is Ahora - TiempoInicio,
    RestanteFloat is max(0.0, TiempoLimite - Transcurrido),
    Restante is ceiling(RestanteFloat),
    Minutos is Restante // 60,
    Segundos is Restante mod 60,
    (   Restante =< 0
    ->  writeln('¡Tiempo cumplido! Se cerrará al terminar la ronda actual.')
    ;   Minutos > 0, Segundos =:= 0
    ->  format('¡Quedan ~w minuto(s)!~n', [Minutos])
    ;   Minutos > 0
    ->  format('¡Quedan ~w min ~w seg!~n', [Minutos, Segundos])
    ;   Restante =< 15
    ->  format('¡Apúrate! Quedan ~w segundos.~n', [Restante])
    ;   format('¡Quedan ~w segundos!~n', [Restante])
    ).

partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite, N1, N2, Err1, Err2, Ac1, Ac2, Turno, JugadasEnRonda) :-
    get_time(Ahora),
    Transcurrido is Ahora - TiempoInicio,
    %  Condiciones de victoria/derrota
    (   \+ hay_ceros(T1)
    ->  nl, write('¡Felicidades!'), write(N1), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   \+ hay_ceros(T2)
    -> nl, write('¡Felicidades!'), write(N2), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   Err1 =< 0
    ->  nl, write(N1), write(' se quedó sin vidas. ¡Gana '), write(N2), write('!'), nl
    ;   Err2 =< 0
    ->  nl, write(N2), write(' se quedó sin vidas. ¡Gana '), write(N1), write('!'), nl
    ;   JugadasEnRonda =:= 2, Transcurrido >= TiempoLimite
    ->  nl, write('=== TIEMPO AGOTADO (RONDA COMPLETA) ==='), nl,
        format('Aciertos de ~w: ~w~n', [N1, Ac1]),
        format('Aciertos de ~w: ~w~n', [N2, Ac2]),
        (   Ac1 > Ac2 
            -> format('¡Gana ~w!~n', [N1])
            ;   Ac2 > Ac1 
            -> format('¡Gana ~w!~n', [N2])
            ;   write('¡Empate!'), nl
        )
    ;   ( JugadasEnRonda =:= 2 -> RondaActual = 0 ; RondaActual = JugadasEnRonda ),
        (   Turno == 1
        ->  limpiar_pantalla,
            format('--- SPEED: TURNO DE ~w (Aciertos: ~w) ---~n', [N1, Ac1]),
            mostrar_tiempo_restante(TiempoInicio, TiempoLimite),
            imprimir_tablero(T1),
            write('Vidas: '), write(Err1), nl,
            menu_versus,
            read_line_to_string(current_input, SOpcion),
            (   number_string(Opcion, SOpcion) 
            ->  true 
            ;   Opcion = -1 
            ),
            (   Opcion == 1
                ->  pedir_jugada(T1, Fila, Col, Valor),
                    (   \+ rango_valido_9(Fila, Col, Valor)
                    ->  nl, write('Entrada invalida.'), nl,
                        partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                    N1, N2, Err1, Err2, Ac1, Ac2, 1, RondaActual)

                    ;   nth1(Fila, T1, FilaLista),
                        nth1(Col, FilaLista, CeldaActual),
                        (   CeldaActual \= 0
                        ->  nl, write('Esa celda ya está ocupada.'), nl,
                            partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                        N1, N2, Err1, Err2, Ac1, Ac2, 1, RondaActual)

                        ;   nth1(Fila, Solucion, FilaSol),
                            nth1(Col, FilaSol, ValorCorrecto),
                            (   Valor =:= ValorCorrecto
                            ->  nl, write('¡Correcto!'), nl,
                                sleep(1.0),
                                reemplazar(T1, Fila, Col, Valor, NuevoT1),
                                N_Ac1 is Ac1 + 1,
                                N_Ronda is RondaActual + 1,
                                partida_speed(NuevoT1, T2, Solucion, TiempoInicio, TiempoLimite,
                                            N1, N2, Err1, Err2, N_Ac1, Ac2, 2, N_Ronda)

                            ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                                sleep(0.5),
                                explicar_jugada(T1, Fila, Col, Valor), nl,
                                N_Err1 is Err1 - 1,
                                N_Ronda is RondaActual + 1,
                                sleep(1.2),
                                partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                            N1, N2, N_Err1, Err2, Ac1, Ac2, 2, N_Ronda)
                            )
                        )
                    )
               ;   Opcion == 2
                ->  nl, write(N1), write(' abandona la partida.'), nl,
                    nl, write(N2), write(' gana 🏆 '), nl,
                    sleep(1.5),
                    menu_principal
                ;   nl, write('Opcion invalida. Intenta de nuevo.'), nl,
                    sleep(0.5),
                    partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite, N1, N2, Err1, Err2, Ac1, Ac2, 1, RondaActual)
            )
            
        ;   limpiar_pantalla,
            format('--- SPEED: TURNO DE ~w (Aciertos: ~w) ---~n', [N2, Ac2]),
            mostrar_tiempo_restante(TiempoInicio, TiempoLimite),
            imprimir_tablero(T2),
            write('Vidas: '), write(Err2), nl,
            menu_versus,
            read_line_to_string(current_input, SOpcion),
            (   number_string(Opcion, SOpcion) 
            ->  true 
            ;   Opcion = -1 
            ),
            (   Opcion == 1
                ->  pedir_jugada(T2, Fila, Col, Valor),
                    (   \+ rango_valido_9(Fila, Col, Valor)
                    ->  nl, write('Entrada invalida.'), nl,
                        partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                    N1, N2, Err1, Err2, Ac1, Ac2, 2, RondaActual)

                    ;   nth1(Fila, T2, FilaLista),
                        nth1(Col, FilaLista, CeldaActual),
                        (   CeldaActual \= 0
                        ->  nl, write('Esa celda ya está ocupada.'), nl,
                            partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                        N1, N2, Err1, Err2, Ac1, Ac2, 2, RondaActual)

                        ;   nth1(Fila, Solucion, FilaSol),
                            nth1(Col, FilaSol, ValorCorrecto),
                            (   Valor =:= ValorCorrecto
                            ->  nl, write('¡Correcto!'), nl,
                                sleep(1.0),
                                reemplazar(T2, Fila, Col, Valor, NuevoT2),
                                N_Ac2 is Ac2 + 1,
                                N_Ronda is RondaActual + 1,
                                partida_speed(T1, NuevoT2, Solucion, TiempoInicio, TiempoLimite,
                                            N1, N2, Err1, Err2, Ac1, N_Ac2, 1, N_Ronda)

                            ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                                sleep(0.5),
                                explicar_jugada(T2, Fila, Col, Valor), nl,
                                N_Err2 is Err2 - 1,
                                N_Ronda is RondaActual + 1,
                                sleep(1.2),
                                partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite,
                                            N1, N2, Err1, N_Err2, Ac1, Ac2, 1, N_Ronda)
                            )
                        )
                    )

                ;   Opcion == 2
                ->  nl, write(N2), write(' abandona la partida.'), nl,
                    nl, write(N1), write(' gana 🏆 '), nl,
                    sleep(1.5),
                    menu_principal
                ;   nl, write('Opcion invalida. Intenta de nuevo.'), nl,
                    sleep(0.5),
                    partida_speed(T1, T2, Solucion, TiempoInicio, TiempoLimite, N1, N2, Err1, Err2, Ac1, Ac2, 2, RondaActual)
            )
        )
    ).
    





