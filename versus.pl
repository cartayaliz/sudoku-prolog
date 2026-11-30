% ============================================
% versus.pl - 
% ============================================

:- consult('logica.pl').
:- consult('interfaz.pl').
:- consult('tests.pl').
:- encoding(utf8).
:- use_module(library(random)).

iniciar_partida:-
    tablero_9x9_facil(T),
    resolver_clpfd(T, Solucion),
    get_time(Tiempo),
    nl, write('Jugador # 1, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N1),
    nl, write('Jugador # 2, ingrese su nombre por favor'), nl,
    read_line_to_string(user_input, N2),
    random_between(1, 2, V),
    nl, write('Eligiendo de manera aleatoria quien comienza...'),nl,
    sleep(0.5),
    (   V == 1 
    ->  write('Comienza el jugador: '), write(N1), nl
    ;   write('Comienza el jugador: '), write(N2), nl
    ),
    sleep(1.5),
    partida(T, T, Solucion, Tiempo, N1, N2, 3, 3, V).
     

partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, Turno):-
    %  Condiciones de victoria/derrota
    (   \+ hay_ceros(T1)
    ->  nl, write('¡Felicidades!'), write(N1), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   \+ hay_ceros(T2)
    -> nl, write('¡Felicidades!'), write(N2), write(' has resuelto el Sudoku y ganas la partida.'), nl
    ;   Err1 =< 0
    ->  nl, write(N1), write(' se quedó sin vidas. ¡Gana'), write(N2), write('!'), nl
    ;   Err2 =< 0
    ->  nl, write(N2), write(' se quedó sin vidas. ¡Gana'), write(N1), write('!'), nl
    
    % Turno del Jugador 1
    ;   Turno == 1
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 1:'), write(N1),write(' ---'), nl,
        imprimir_tablero(T1),
        write('Vidas: '), write(Err1), nl,
        pedir_jugada(T1, Fila, Col, Valor),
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
                    reemplazar(T1, Fila, Col, Valor, NuevoT1), 
                    partida(NuevoT1, T2, TableroSolucion, TiempoInicio,N1, N2, Err1, Err2, 2)
                ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                    explicar_jugada(T1, Fila, Col, Valor), nl,
                    N_Err1 is Err1 - 1,
                    partida(T1, T2, TableroSolucion, TiempoInicio,N1, N2, N_Err1, Err2, 2)
                )
            )
        )
        %  Turno del Jugador 2
    ;   Turno == 2
    ->  limpiar_pantalla,
        nl, write('--- TURNO DEL JUGADOR 2:'), write(N2),write(' ---'), nl,
        imprimir_tablero(T2),
        write('Vidas: '), write(Err2), nl,
        pedir_jugada(T2, Fila, Col, Valor),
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
                    reemplazar(T2, Fila, Col, Valor, NuevoT2), 
                    partida(T1, NuevoT2, TableroSolucion, TiempoInicio, N1, N2, Err1, Err2, 1)
                ;   nl, write('Incorrecto. Pierdes una vida.'), nl,
                    explicar_jugada(T2, Fila, Col, Valor), nl,
                    N_Err2 is Err2 - 1,
                    partida(T1, T2, TableroSolucion, TiempoInicio, N1, N2, Err1, N_Err2, 1)
                )
            )
        )
    ).