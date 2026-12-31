# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 5.085 bytes |
| Datos | 11.299 bytes |
| Instrucciones | 2.474 |
| Comentadas | 1.091, el 44,1 % |
| Rutinas y etiquetas | 246 |
| sha1 del volcado | `e5171c368883de03fc8d75e61bf23d954ec1bba4` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 267 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Todo el mapa en la memoria

El mapa son **6.000 bytes**, uno por casilla, y ahí están también los personajes: el que se mueve escribe su dibujo en la casilla nueva y borra la vieja. Para saber si hay un enemigo delante basta con leer un byte.

Cada casilla son cuatro caracteres seguidos, así que el número de la casilla ya es el del primero: `pinta_el_mapa` (0x9451) no necesita ninguna tabla.

## 230 fichas de ocho bytes

Columna, fila, clase, fuerza, cómo está y victorias. En cada turno se mueven los tuyos y **solo 30 enemigos**, los del tramo en que está el rey. Los demás se quedan quietos hasta que él llegue.

## Los sprites, solo para los rótulos

![los sprites](../imagenes/sprites.png)

*Los 24 de los rótulos y de las figuras de arriba, y los dos reyes en grande del final, que son tres sprites cada uno, uno por color.*

Nada de lo que se mueve en el campo es un sprite, y por eso todos van a saltos de una casilla. En los finales el rey pequeño también es una casilla del mapa.

## Lo que sobra

- Una rutina que escribe espacios, en 0x83E4, a la que no llama nadie.
- Los dos ruidos sin uso.
- 448 bytes repetidos: una copia del final de los colores.

## Qué se ha comprobado

- Una vuelta entera, del principio a la victoria, con las teclas y en nuestro emulador, con las cinco vueltas atrás ya dichas. Y el comienzo de la segunda.
- Las cárceles, las barreras, la emboscada, las calaveras y los dos finales, en partidas jugadas. **En ninguna imagen se ha escrito nada en la memoria.**
- De la tercera vuelta en adelante, solo está leído en el código.
- No hemos jugado con joystick.
- No está probado en un MSX de verdad.
