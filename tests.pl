% ============================================
% tests.pl - Tableros de prueba
% ============================================

tablero_4x4([[1,0,0,4],
             [0,4,0,0],
             [0,0,4,0],
             [4,0,0,1]]).

tablero_4x4_facil([[1,2,3,4],
                   [3,4,1,2],
                   [2,1,4,0],
                   [4,3,0,1]]).
 % swipl -s logica.pl -g "tablero_4x4_facil(T), resolver_puro(T, R), imprimir_tablero(R)" -t halt


tablero_4x4_medio([[1,0,0,4],
                   [0,0,1,0],
                   [0,1,0,0],
                   [4,0,0,1]]).
% swipl -s logica.pl -g "tablero_4x4_medio(T), resolver_puro(T, R), imprimir_tablero(R)" -t halt

% Solucion esperada en ambos casos
 % 1  2  3  4
 % 3  4  1  2
 % 2  1  4  3
 % 4  3  2  1