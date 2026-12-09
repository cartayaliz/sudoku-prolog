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

 solucion_base_4x4([
    [1,2,3,4],
    [3,4,1,2],
    [2,1,4,3],
    [4,3,2,1]
]).

 tablero_9x9_facil([[5,3,0,0,7,0,0,0,0],
                    [6,0,0,1,9,5,0,0,0],
                    [0,9,8,0,0,0,0,6,0],
                    [8,0,0,0,6,0,0,0,3],
                    [4,0,0,8,0,3,0,0,1],
                    [7,0,0,0,2,0,0,0,6],
                    [0,6,0,0,0,0,2,8,0],
                    [0,0,0,4,1,9,0,0,5],
                    [0,0,0,0,8,0,0,7,9]]).

% swipl -s logica.pl -g " tablero_9x9_facil(T), resolver_clpfd(T, R), imprimir_tablero(R)" -t halt

tablero_9x9_medio([[0,0,0,2,6,0,7,0,1],
                   [6,8,0,0,7,0,0,9,0],
                   [1,9,0,0,0,4,5,0,0],
                   [8,2,0,1,0,0,0,4,0],
                   [0,0,4,6,0,2,9,0,0],
                   [0,5,0,0,0,3,0,2,8],
                   [0,0,9,3,0,0,0,7,4],
                   [0,4,0,0,5,0,0,3,6],
                   [7,0,3,0,1,8,0,0,0]]).
                   
% swipl -s logica.pl -g "tablero_9x9_medio(T), resolver_clpfd(T, R), imprimir_tablero(R)" -t halt