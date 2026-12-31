# Secretos

## El rey puede ganar solo

Los otros 49 no hacen falta. Nuestro programa mandó **solo al rey** y llegó a matar a Ogereth en unos **cuatro minutos**: 26 victorias y 155 enemigos todavía vivos.

Hizo trampa en una cosa: perdió cinco combates por el camino, y cada vez volvió a la jugada anterior.

## Se pelea mejor hacia atrás

Si el que ataca va **a la derecha**, suma dos puntos. No parece una regla: el juego guarda un 2 para escoger el dibujo que mira a la derecha, y la rutina `suma_los_puntos` (0x8AC6) suma ese mismo número.

## Los guardias temen a los soldados

Es el enemigo más fuerte, pero ante un soldado, raso o de oro, su fuerza pasa a cero: `soldado_contra_guardia` (0x8ABB). Un soldado de oro que empiece con 14 puntos les gana casi tres de cada cuatro veces.

## Los rótulos que sobran en la demostración

![la demostración](../imagenes/demostracion.gif)

*Si nadie pulsa nada en el título, juega el cartucho solo.*

Las letras de ASCII y de MSX del título son sprites, y en la demostración **se quedan puestas encima del campo**. En una partida se esconden.

En la demostración no hay sonido, y cada uno va por su lado: el azar elige la dirección de cada soldado.
