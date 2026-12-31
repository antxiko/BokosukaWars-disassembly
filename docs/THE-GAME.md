# The game

![the title screen](imagenes/portada.png)

You are a king with **50 men** and you have to cross **600 columns of map**, from right to left, to the enemy king's castle. Another **180** are waiting. There is no shooting and no jumping: you bump into someone and the game does the sums.

| | |
|---|---|
| Cursor keys or joystick | Move the troops |
| Space or button | Change who you command |

There is no score. At the bottom you see which column the king is in, his strength (the K) and the two strengths of the last fight, all multiplied by ten. At the top, how many are left on each side.

## Who you command

![who you command](imagenes/a_quien_se_manda.gif)

*First everybody, then the king, the soldiers and the knights. Played by a program of ours with the keys, at MSX speed.*

The button goes round: **everybody, the king, the soldiers, the knights**. Those who obey stay white at the top. They all move at once, in the same direction.

## A fight

![a fight](imagenes/un_combate.gif)

The **B** is a fight. The game draws a random number from 0 to 59, adds your strength and takes away the enemy's. **With 30 or more, you win**; otherwise you die. That gives these odds:

| | |
|---|---|
| The king (22) against an enemy of 10 | 70% |
| A knight (15) against one of 10 | 58% |
| A soldier (3) against one of 10 | 38% |

- Every win gives you **one point of strength**, up to the tenth.
- A soldier with three wins, or a knight with four, **turns gold** and gains eight more.
- Enemies **never attack**: they only step on empty squares. The one who bumps is always you.
- If the king dies, the game is over.

## Your people and theirs

![the characters](imagenes/personajes.png)

*Top to bottom: the king, the soldiers and the knights; the last two once gold; and the eight enemies, two poses each.*

The cartridge gives them no names. The ones in this table are ours, except Ogereth, which is what this game's enemy king is known as.

| Enemy | How many | Strength | What he does |
|---|---|---|---|
| Ogereth, with a crown | 1 | 10 | Moves at random. **Only the king can beat him** |
| The horned one | 40 | 10 | Chases the king |
| The red hood | 60 | 1 | Goes in a group: chases his leader and, if he is dead, the king |
| The leader, in pink | 15 | 5 | Goes back and forth depending on the king's column |
| The blue one | 25 | 3 | At random, around the prisons |
| The green guard | 9 | 25 | In the castle; half the time he chases |
| The walled-in one | 6 | 3 | Does not move: he is an ambush |
| The ones who come out with him | 24 | 7 | Hidden until then; after that they chase the king |

## How it ends

![winning](imagenes/gana.gif)

![losing](imagenes/pierde.gif)

*Both were played: our program won a game and lost a few fights on the way.*

If you win, **another lap** starts, with one more red square at the top, enemies one point stronger and skulls on the ground. There are five different laps; the fifth repeats.
