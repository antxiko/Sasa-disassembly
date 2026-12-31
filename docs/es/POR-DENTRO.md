# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 9.741 bytes |
| Datos | 6.643 bytes |
| Instrucciones | 4.091 |
| Comentadas | 1.845, el 45,1 % |
| Rutinas y etiquetas | 512 |
| sha1 del volcado | `e767c0239b79821463fa42f2c1989d3fd1b4b868` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 111 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato del sprite o qué rutina se toca.

## Todo dentro de la interrupción

`interrupcion` (0x81D4) es el juego entero: el programa principal solo da vueltas sin hacer nada.

Y no vuelve por la BIOS. Para tomar el control, el arranque llena de ceros los ganchos del sistema, que en el Z80 son la instrucción «no hagas nada», y al final pone un salto. La BIOS llama al primer gancho y **resbala por los ceros** hasta llegar ahí. Luego el juego tira de la pila los once pares de registros que la BIOS había guardado.

## Cuatro juegos en uno

Las cuatro escenas comparten las rutinas, pero no se comportan igual. Al empezar cada una se copian a la memoria **once saltos**, que dicen cómo se dispara, cómo empuja el retroceso, qué pasa al dar a un enemigo... La vuelta de cada escena es una lista de llamadas:

| Escena | Rutina |
|---|---|
| El aire | `vuelta_aire` |
| La fábrica | `vuelta_fabrica` |
| El mar | `vuelta_mar` |
| La sala | `vuelta_sala` |

## El retroceso

Doce pasos, cada vez más cortos y más lentos: 3, 3, 2, 2, 2, 1, 1... En la sala son todos iguales, porque nada frena.

## Más de cuatro en una línea

Un MSX solo pinta cuatro sprites en la misma línea. Cuando el chip avisa de que ha dejado alguno fuera, el juego **cambia el orden** en la vuelta siguiente, para que no falte siempre el mismo. El tirador va siempre delante.

## Los dibujos

![los sprites](../imagenes/sprites.png)

*Los setenta y cinco sprites de la ROM. Los que miran hacia el otro lado se sacan dándolos la vuelta.*

## Qué se ha comprobado

- Las cuatro escenas, pasadas con las teclas en nuestro emulador.
- Lo del azar, en la segunda fábrica.
- No hemos jugado de dos en dos ni con joystick.
- No está probado en un MSX de verdad.
