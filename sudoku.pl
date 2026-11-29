% ============================================
% sudoku.pl - Archivo principal del proyecto
% ============================================
:- encoding(utf8).
:- consult('logica.pl').
:- consult('interfaz.pl').
:- consult('tutor.pl').

% Punto de entrada del programa
iniciar :-
    write('¡Bienvenido al Sudoku en Prolog!'), nl,
    write('Cargando lógica...'), nl,
    write('Sistema listo.'), nl.