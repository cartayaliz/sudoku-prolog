% ============================================
% sudoku.pl - Archivo principal del proyecto
% ============================================

:- consult('logica.pl').

% Punto de entrada del programa
iniciar :-
    write('¡Bienvenido al Sudoku en Prolog!'), nl,
    write('Cargando lógica...'), nl,
    write('Sistema listo.'), nl.