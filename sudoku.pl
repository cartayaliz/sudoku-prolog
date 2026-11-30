% ============================================
% sudoku.pl - Archivo principal del proyecto
% ============================================
:- encoding(utf8).
:- consult('logica.pl').
:- consult('interfaz.pl').
:- consult('tutor.pl').
:- consult('versus.pl').

% Punto de entrada del programa
iniciar :-
    write('¡Bienvenido al Sudoku en Prolog!'), nl,
    sleep(0.5),
    write('Cargando lógica...'), nl,
    sleep(0.5),
    write('Sistema listo.'), nl,
    sleep(0.5),
    menu_principal.    
