# Secrets

## The king can win alone

The other 49 are not needed. Our program commanded **only the king** and got to kill Ogereth in about **four minutes**: 26 wins, with 155 enemies still alive.

It cheated at one thing: it lost five fights on the way, and each time it went back to the move before.

## Fighting backwards is better

If the attacker is moving **to the right**, he gets two extra points. It does not look like a rule: the game keeps a 2 to pick the picture facing right, and the routine `suma_los_puntos` (0x8AC6) adds that same number.

## The guards fear the soldiers

He is the strongest enemy, but against a soldier, plain or gold, his strength becomes zero: `soldado_contra_guardia` (0x8ABB). A freshly gold soldier with 14 points beats them almost three times out of four.

## The signs left over in the demonstration

![the demonstration](imagenes/demostracion.gif)

*If nobody presses anything on the title screen, the cartridge plays by itself.*

The ASCII and MSX letters of the title screen are sprites, and in the demonstration **they stay on top of the field**. In a real game they are hidden.

The demonstration has no sound, and everyone goes their own way: chance picks each soldier's direction.
