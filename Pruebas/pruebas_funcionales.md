# Plan de pruebas funcionales

## Resolución y generación

### Resolución de Sudoku 4x4

#### Cargar el proyecto

En SWI-Prolog ejecutamos:
?- [sudoku].

Debe devolver true.

#### Ejecutar la resolución 4x4

?- resolver_puro([
[1,0,0,4],
[0,4,1,0],
[0,1,4,0],
[4,0,0,1]
], Solucion).

#### Resultado esperado

Solucion = [
[1,2,3,4],
[3,4,1,2],
[2,1,4,3],
[4,3,2,1]
].

#### Evidencia

![Sudoku 4x4 ](/Pruebas/4x4.png)

### Resolución de Sudoku 9x9

#### Ejecutar la resolución 9x9

?- resolver_clpfd([
[5,3,0,0,7,0,0,0,0],
[6,0,0,1,9,5,0,0,0],
[0,9,8,0,0,0,0,6,0],
[8,0,0,0,6,0,0,0,3],
[4,0,0,8,0,3,0,0,1],
[7,0,0,0,2,0,0,0,6],
[0,6,0,0,0,0,2,8,0],
[0,0,0,4,1,9,0,0,5],
[0,0,0,0,8,0,0,7,9]
], Solucion).

#### Resultado esperado:

una matriz 9x9 completa, sin ceros y respetando las reglas del Sudoku.

#### Evidencia

![Sudoku 4x4 ](/Pruebas/9x9.png)

- resolver_clpfd/2 encontró una solución.
- length(Solucion, 9) se cumplió.
- forall(...) comprobó que las nueve filas tienen nueve elementos.

SWI-Prolog muestra la solución abreviada porque es larga. No es un error. Se obtuvo la respuesta esperada.

### Generación de tableros

#### Generación de Sudoku 4x4

Se ejecutó el generador solicitando ocultar 6 celdas:

?- generar_sudoku_4x4(6, Tablero, Solucion).

#### Resultado esperado

Generar un tablero jugable de 4x4.

Ocultar 6 celdas representadas por ceros.

Obtener una solución completa de 4x4.

#### Resultado obtenido

El generador devolvió correctamente el tablero jugable y su solución:

Tablero = [
[0,0,3,4],
[0,0,1,2],
[0,1,4,3],
[4,3,2,0]
],

Solucion = [
[1,2,3,4],
[3,4,1,2],
[2,1,4,3],
[4,3,2,1]
].

La generación se realizó correctamente.

#### Evidencia

![Generación 4x4 ](/Pruebas/Generacion4x4.png)

#### Generación de Sudoku 9x9

Se ejecutó el generador solicitando ocultar 40 celdas:

?- generar_sudoku(40, Tablero, Solucion).

#### Resultado esperado

Generar un tablero jugable de 9x9.

Ocultar 40 celdas representadas por ceros.

Obtener una solución completa de 9x9.

#### Resultado obtenido

El generador devolvió correctamente el tablero jugable y su solución.

Se realizaron comprobaciones adicionales:

tablero_valido(Solucion) devolvió verdadero.

tablero_valido(Tablero) devolvió verdadero.

Se contaron los ceros del tablero mediante findall/3 y length/2.

Se obtuvieron exactamente 40 celdas ocultas.

#### Evidencia

![Generación 9x9 ](/Pruebas/Generacion9x9.png)

### Prueba de niveles de dificultad

Los niveles de dificultad se determinan mediante la cantidad de celdas ocultas en el tablero.

Se realizaron pruebas con tres cantidades diferentes:

#### Fácil

?- generar_sudoku(30, Tablero, Solucion),
findall(1, (member(Fila, Tablero), member(0, Fila)), Ceros),
length(Ceros, Cantidad).

##### Resultado obtenido: Cantidad = 30.

#### Medio

?- generar_sudoku(40, Tablero, Solucion),
findall(1, (member(Fila, Tablero), member(0, Fila)), Ceros),
length(Ceros, Cantidad).

##### Resultado obtenido: Cantidad = 40.

#### Difícil

?- generar_sudoku(50, Tablero, Solucion),
findall(1, (member(Fila, Tablero), member(0, Fila)), Ceros),
length(Ceros, Cantidad).

##### Resultado obtenido: Cantidad = 50.

Los tres niveles generaron correctamente los tableros con la cantidad de celdas ocultas solicitada.

#### Evidencia

![Generación según dificultad ](/Pruebas/GeneracionxDificultadpng)

## Modo tutor

### Aplicación de pistas

Se ejecutó una prueba para comprobar el funcionamiento del sistema de pistas del modo tutor utilizando un tablero 4x4.

#### Consulta ejecutada:

```prolog
Tablero = [
    [0, 2, 3, 4],
    [3, 4, 1, 2],
    [2, 1, 4, 3],
    [4, 3, 2, 1]
],
aplicar_pista(Tablero, NuevoTablero).
```

#### Resultado esperado:

El sistema debe identificar una celda con un único candidato y colocar automáticamente el valor correspondiente.

#### Resultado obtenido:

El sistema identificó que la primera celda debía contener el valor `1` y devolvió el siguiente tablero:

```prolog
[
    [1, 2, 3, 4],
    [3, 4, 1, 2],
    [2, 1, 4, 3],
    [4, 3, 2, 1]
]
```

La prueba se ejecutó correctamente. Se comprobó que la pista se aplicó en la celda vacía y que los demás valores permanecieron intactos.

#### Evidencia:

![Pista](/Pruebas/Pista.png)

### Validación y explicación de jugadas incorrectas

Se ejecutó una prueba para comprobar que el modo tutor identifica y explica los errores cometidos al introducir un número incorrecto.

#### Consulta ejecutada:

```prolog
Tablero = [
    [0, 2, 3, 4],
    [3, 4, 1, 2],
    [2, 1, 4, 3],
    [4, 3, 2, 1]
],
explicar_jugada(Tablero, 1, 1, 2).
```

#### Resultado esperado:

El sistema debe detectar que el número elegido ya se encuentra en la fila correspondiente y mostrar un mensaje explicativo.

#### Resultado obtenido:

```text
El número elegido ya se encuentra en esa fila
```

La prueba se ejecutó correctamente. El sistema identificó el conflicto y explicó el motivo de la jugada inválida.

#### Evidencia:

![Explicación de jugada](/Pruebas/ExplicarJugada.png)

### Sistema de vidas

Se realizaron pruebas para comprobar el funcionamiento del contador de vidas del modo tutor.

El jugador comienza la partida con 3 vidas, según la inicialización del estado:

```prolog
jugar(estado(T_Final, Solucion, 3, Tiempo)).
```

Se comprobó el comportamiento del contador ante respuestas incorrectas:

| Situación                    | Vidas restantes |
| ---------------------------- | --------------: |
| Inicio de partida            |               3 |
| Primera respuesta incorrecta |               2 |
| Segunda respuesta incorrecta |               1 |
| Tercera respuesta incorrecta |               0 |

#### Resultado obtenido:

- El contador comienza correctamente en 3.
- Cada respuesta incorrecta resta una vida.
- Al llegar a 0 vidas, se activa la condición de derrota.

La lógica del sistema de vidas funcionó correctamente en las pruebas realizadas.

### Validación de jugadas correctas

Se realizó una prueba para comprobar que el modo tutor acepta una respuesta correcta, actualiza el tablero y conserva las vidas del jugador.

#### Consulta ejecutada:

```prolog
Tablero = [
    [0, 2, 3, 4],
    [3, 4, 1, 2],
    [2, 1, 4, 3],
    [4, 3, 2, 1]
],
Errores = 3,
Valor = 1,
reemplazar(Tablero, 1, 1, Valor, NuevoTablero).
```

#### Resultado esperado:

- El valor correcto se coloca en la celda seleccionada.
- El tablero se actualiza.
- El contador de vidas permanece sin cambios.

#### Resultado obtenido:

El tablero se actualizó correctamente y la primera celda pasó de `0` a `1`.

Las vidas permanecieron en `3`.

La prueba se ejecutó correctamente.

#### Evidencia:

![Jugada Correcta](/Pruebas/JugadaCorrecta.png)

### Comprobación de la condición de victoria

Se realizó una prueba para verificar que el modo tutor reconoce cuándo el jugador ha completado correctamente el Sudoku.

#### Consulta ejecutada:

```prolog
Tablero = [
    [1, 2, 3, 4],
    [3, 4, 1, 2],
    [2, 1, 4, 3],
    [4, 3, 2, 1]
],
( \+ hay_ceros(Tablero) ->
    writeln('¡Felicidades, has resuelto el Sudoku!')
;
    writeln('El Sudoku todavía está incompleto')
).
```

#### Resultado esperado:

Cuando el tablero no contiene celdas vacías, el sistema debe reconocer que el Sudoku está resuelto y mostrar el mensaje de victoria.

#### Resultado obtenido:

```text
¡Felicidades, has resuelto el Sudoku!
```

La prueba se ejecutó correctamente. El sistema identificó que no quedaban celdas vacías y activó el mensaje de victoria.

#### Evidencia:

![Victoria](/Pruebas/CondiciondeVictoria.png)

### Comprobación de la condición de derrota

Se realizó una prueba para verificar que el modo tutor reconoce cuándo el jugador se queda sin vidas.

#### Consulta ejecutada:

```prolog
Errores = 0,
(Errores =< 0 ->
    writeln('¡Juego terminado! Te has quedado sin vidas.')
;
    writeln('La partida continúa.')
).
```

#### Resultado esperado:

Cuando el contador de vidas llega a cero, el sistema debe finalizar la partida y mostrar el mensaje de derrota.

#### Resultado obtenido:

```text
¡Juego terminado! Te has quedado sin vidas.
```

La prueba se ejecutó correctamente. El sistema detectó que el jugador se había quedado sin vidas y activó el mensaje de derrota.

#### Evidencia:

![Derrota](/Pruebas/Derrota.png)

### Actualización del tablero y alternancia de turnos (1 vs. 1)

#### Objetivo:

Comprobar que una jugada correcta modifica únicamente el tablero del jugador correspondiente y que el turno pasa al siguiente jugador.

#### Procedimiento:

Se prepararon dos tableros iguales con una celda vacía en la primera posición. Se simuló una jugada correcta del jugador 1 colocando el valor 1.

#### Resultado obtenido:

- El tablero del jugador 1 se actualizó correctamente.
- El tablero del jugador 2 permaneció intacto.
- Las vidas de ambos jugadores se mantuvieron en 3.
- El siguiente turno quedó asignado al jugador 2.

Estado: APROBADA.

**Observación:** Se verificó la lógica de actualización y alternancia mediante una simulación controlada, no mediante una partida interactiva completa.

#### Evidencia:

![Alterando turnos en 1 vs 1](/Pruebas/Turnos.png)

### Pérdida de vidas por jugada incorrecta (1 vs. 1)

#### Objetivo:

Comprobar que una jugada incorrecta descuenta una vida únicamente al jugador que comete el error.

#### Procedimiento:

Se estableció que ambos jugadores comenzaran con 3 vidas. Se simuló una respuesta incorrecta del jugador 1 y se calculó el descuento correspondiente.

#### Resultado obtenido:

Jugador 1: pasó de 3 a 2 vidas.

Jugador 2: conservó sus 3 vidas.

Estado: APROBADA.

**Observación:** Se verificó el cálculo de vidas de forma aislada, no mediante una jugada interactiva completa en partida/9.

### Condición de derrota por pérdida de vidas (1 vs. 1)

#### Objetivo:

Verificar que la partida finalice cuando uno de los jugadores se queda sin vidas y que se declare ganador al oponente.

#### Procedimiento:

Se estableció que el jugador 1 tuviera 0 vidas y el jugador 2 conservara 3.

#### Resultado obtenido:

Se detectó que el jugador 1 se quedó sin vidas.

Se mostró el mensaje de derrota del jugador 1.

Se declaró ganador al jugador 2.

Estado: APROBADA.

**Observación:** Se comprobó la condición de derrota de forma aislada, no mediante una partida interactiva completa.

### Victoria al completar el Sudoku (1 vs. 1)

#### Objetivo:

Comprobar que un jugador gana cuando completa todas las celdas de su tablero.

#### Procedimiento:

Se utilizó un tablero 9x9 completamente resuelto y se evaluó la condición `\+ hay_ceros/1`.

#### Resultado obtenido:

- Se comprobó que el tablero no contenía celdas vacías.
- Se mostró el mensaje de victoria.
- Se reconoció al jugador 1 como ganador.

Estado: APROBADA.

**Observación:** Se verificó la condición de victoria de forma aislada, no mediante una partida interactiva completa.

### Abandono de un jugador (1 vs. 1)

#### Objetivo:

Comprobar que, cuando un jugador abandona la partida, el oponente sea declarado ganador.

#### Procedimiento:

Se simuló que el jugador 1 seleccionara la opción 2 del menú, correspondiente a abandonar la partida.

#### Resultado obtenido:

- Se mostró el mensaje de abandono del jugador 1.
- Se declaró ganador al jugador 2.

Estado: APROBADA.

**Observación:** Se verificó la condición de abandono de forma aislada, no mediante la interacción completa con el menú.

### Captura de jugadas por teclado (1 vs. 1)

#### Objetivo:

Comprobar que el sistema solicite y reciba correctamente los datos de una jugada.

#### Procedimiento:

Se ejecutó `pedir_jugada/4` utilizando un tablero 9x9 y se introdujeron los valores 1 para fila, 1 para columna y 1 para valor.

#### Resultado obtenido:

- Se solicitaron correctamente los tres datos.
- Los valores fueron recibidos y convertidos a números.
- El predicado devolvió `Fila = 1`, `Col = 1` y `Valor = 1`.

Estado: APROBADA.

### Partida interactiva, independencia de tableros y alternancia de turnos (1 vs. 1)

#### Objetivo:

Verificar el funcionamiento de una partida real entre dos jugadores.

#### Procedimiento:

Se inició una partida con Ana y Luis. Ana comenzó y colocó correctamente el número 2 en la primera fila y columna. Después, Luis colocó el mismo número en su propio tablero.

#### Resultado obtenido:

- Se registraron correctamente ambos jugadores.
- El sistema seleccionó aleatoriamente al jugador inicial.
- Ana realizó una jugada correcta.
- El turno pasó a Luis.
- Luis realizó correctamente su jugada.
- Ambos tableros conservaron sus cambios de manera independiente.
- Ana mantuvo sus 3 vidas al comenzar su siguiente turno.

Estado: APROBADA.

#### Evidencia:

![Partida ](/Pruebas/Partida1.png)
![Partida ](/Pruebas/Partida2.png)
![Partida ](/Pruebas/Partida3.png)
![Partida ](/Pruebas/Partida4.png)

### Penalización por jugada incorrecta

#### Objetivo:

Comprobar que una jugada incorrecta descuenta una vida únicamente al jugador que la realiza y que el turno pasa al oponente.

#### Procedimiento:

Iniciar una partida de 1 vs. 1.

Realizar una jugada correcta con Ana y otra con Luis.

En el siguiente turno de Ana, introducir un valor incorrecto en una celda vacía.

Comprobar las vidas de ambos jugadores cuando comienza el turno de Luis.

#### Resultado esperado:

El sistema identifica la jugada como incorrecta.

Ana pierde una vida: pasa de 3 a 2.

Luis conserva sus 3 vidas.

El turno pasa a Luis.

Estado: APROBADA.

#### Evidencia:

![Partida ](/Pruebas/Partida5.png)
![Partida ](/Pruebas/Partida6.png)

### Inicio de partida Speed Sudoku

#### Objetivo:

Verificar el inicio de una partida, el registro de jugadores y la visualización del tiempo límite.

#### Procedimiento:

1. Ejecutar `iniciar_speed(50, 360)`.
2. Registrar los nombres de ambos jugadores.
3. Comprobar quién inicia la partida.
4. Verificar que se muestre el tablero, el tiempo y las vidas.

#### Resultado obtenido:

- Jugadores registrados: Dania y Ale.
- Dania inicia la partida.
- Se muestra un tablero de Sudoku 9×9.
- Tiempo límite: 360 segundos (6 minutos).
- Vidas iniciales: 3.
- Aciertos iniciales: 0.

Estado: APROBADA.

### Prueba: Jugadas incorrectas y control de vidas

**Objetivo:** Verificar que cada jugador pierde una vida únicamente cuando comete un error y que los turnos se alternan.

**Procedimiento y resultados:**

1. Dania introduce un valor incorrecto. El sistema muestra un mensaje de error y pasa el turno a Ale.
2. Ale introduce un valor que ya aparece en la fila. El sistema identifica el conflicto y pasa el turno a Dania.
3. Se comprueba que Dania conserva 2 vidas.
4. Ale vuelve a aparecer con 2 vidas, confirmando que también recibió su penalización.

**Resultado:** Las penalizaciones se aplican individualmente y los turnos se alternan correctamente.

**Estado:** APROBADA.

#### Evidencia:

![Speed ](/Pruebas/Speed1.png)
![Speed ](/Pruebas/Speed2.png)
![Speed ](/Pruebas/Speed3.png)

### Aceptación de una jugada correcta

#### Objetivo:

Comprobar que el sistema acepta una respuesta correcta.

#### Procedimiento:

Dania introduce el valor 1 en la fila 1, columna 2.

#### Resultado obtenido:

- El sistema muestra «¡Correcto!».
- La jugada es aceptada.
- El turno pasa a Ale.

Estado: APROBADA.

#### Evidencia:

![Speed ](/Pruebas/Speed4.png)
![Speed ](/Pruebas/Speed5.png)

### Tiempo agotado y comparación de aciertos

#### Objetivo:

Verificar que Speed Sudoku finaliza al agotarse el tiempo y determina el resultado según los aciertos de cada jugador.

#### Procedimiento:

1. Iniciar una partida con dos jugadores y un límite de 360 segundos.
2. Realizar jugadas durante la partida.
3. Completar una ronda.
4. Comprobar el resultado cuando se agota el tiempo.

#### Resultado obtenido:

- El sistema muestra el mensaje «TIEMPO AGOTADO (RONDA COMPLETA)».
- Aciertos de Dania: 1.
- Aciertos de Ale: 1.
- El sistema declara «¡Empate!».
- La partida finaliza correctamente.

Estado: APROBADA.

#### Evidencia:

![Speed ](/Pruebas/Speed6.png)

**Nota sobre las evidencias:** Se incluyen capturas de pantalla de las pruebas funcionales más representativas y de la mayoría de los escenarios comprobados. Debido a la cantidad de pruebas realizadas, no se generó una captura individual para cada ejecución. Sin embargo, los comandos utilizados y los resultados obtenidos están documentados en el plan de pruebas, por lo que es posible reproducir las verificaciones directamente en SWI-Prolog.
