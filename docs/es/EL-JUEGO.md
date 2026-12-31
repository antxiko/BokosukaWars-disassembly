# El juego

![la portada](../imagenes/portada.png)

Eres un rey con **50 soldados** y tienes que cruzar **600 columnas de mapa**, de derecha a izquierda, hasta el castillo del rey enemigo. Le esperan otros **180**. No hay disparos ni saltos: chocas contra alguien y el juego echa cuentas.

| | |
|---|---|
| Cursores o joystick | Mover a la tropa |
| Espacio o botón | Cambiar a quién mandas |

No hay puntos. Abajo se ve en qué columna está el rey, su fuerza (la K) y las dos fuerzas del último combate, todas multiplicadas por diez. Arriba, cuántos quedan de cada bando.

## A quién mandas

![a quién se manda](../imagenes/a_quien_se_manda.gif)

*Primero todos, y luego el rey, los soldados y los caballeros. Lo juega un programa nuestro con las teclas, a la velocidad del MSX.*

El botón pasa de uno a otro: **todos, el rey, los soldados, los caballeros**. Arriba quedan en blanco los que obedecen. Todos los que obedecen van a la vez en la misma dirección.

## Un combate

![un combate](../imagenes/un_combate.gif)

La **B** es un combate. El juego saca un número al azar de 0 a 59, le suma tu fuerza y le resta la del enemigo. **Con 30 o más, ganas**; si no, mueres tú. Así salen las probabilidades de ganar:

| | |
|---|---|
| El rey (22) contra un enemigo de 10 | 70 % |
| Un caballero (15) contra uno de 10 | 58 % |
| Un soldado (3) contra uno de 10 | 38 % |

- Cada victoria te da **un punto de fuerza**, hasta la décima.
- Un soldado con tres victorias, o un caballero con cuatro, **se vuelve de oro** y gana ocho puntos más.
- Los enemigos **nunca atacan**: solo pisan casillas vacías. El que choca siempre eres tú.
- Si muere el rey, se acaba la partida.

## Tu gente y la suya

![los personajes](../imagenes/personajes.png)

*De arriba abajo: el rey, los soldados y los caballeros; los dos ya de oro; y los ocho enemigos, dos posturas de cada uno.*

El cartucho no les pone nombre. Los de esta tabla son nuestros, salvo Ogereth, que es como se conoce al rey enemigo de este juego.

| Enemigo | Cuántos | Fuerza | Qué hace |
|---|---|---|---|
| Ogereth, con corona | 1 | 10 | Se mueve al azar. **Solo puede ganarle el rey** |
| El de los cuernos | 40 | 10 | Persigue al rey |
| La capucha roja | 60 | 1 | Va en grupo: persigue a su jefe, y si ha muerto, al rey |
| El jefe, de rosa | 15 | 5 | Va y viene según la columna en que esté el rey |
| El azul | 25 | 3 | Al azar, alrededor de las cárceles |
| El guardia verde | 9 | 25 | En el castillo; la mitad de las veces persigue |
| El tapiado | 6 | 3 | No se mueve: es una emboscada |
| Los que salen con él | 24 | 7 | Escondidos hasta entonces; luego persiguen al rey |

## Cómo acaba

![ganar](../imagenes/gana.gif)

![perder](../imagenes/pierde.gif)

*Las dos, jugadas: nuestro programa ganó una partida y perdió unos cuantos combates por el camino.*

Si ganas empieza **otra vuelta**, con un cuadro rojo más arriba, los enemigos un punto más fuertes y calaveras en el suelo. Hay cinco vueltas distintas; la quinta se repite.
