# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 5,085 bytes |
| Data | 11,299 bytes |
| Instructions | 2,474 |
| Commented | 1,091, 44.1% |
| Routines and labels | 246 |
| sha1 of the dump | `e5171c368883de03fc8d75e61bf23d954ec1bba4` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 267 are written by hand, besides the names of the routines; the rest say which variable, which data or which routine each thing is. The listing is in Spanish.

## The whole map in memory

The map is **6,000 bytes**, one per square, and the characters are in there too: whoever moves writes his picture in the new square and wipes the old one. To know whether there is an enemy ahead, reading one byte is enough.

Each square is four consecutive characters, so the square's number already is the number of the first: `pinta_el_mapa` (0x9451) needs no table.

## 230 records of eight bytes

Column, row, class, strength, state and wins. Each turn moves your people and **only 30 enemies**, those of the stretch the king is in. The rest stand still until he arrives.

## Sprites, only for the signs

![the sprites](imagenes/sprites.png)

*The 24 of the signs and the figures at the top, and the two big kings of the ending, which are three sprites each, one per colour.*

Nothing that moves on the field is a sprite, and that is why they all jump a whole square. In the endings the small king is a map square too.

## Leftovers

- A routine that writes spaces, at 0x83E4, that nobody calls.
- The two unused noises.
- 448 repeated bytes: a copy of the end of the colours.

## What has been checked

- A whole lap, from start to victory, with the keys and on our emulator, with the five steps back already mentioned. And the beginning of the second.
- Prisons, barriers, the ambush, the skulls and both endings, in played games. **Nothing was written to memory for any picture.**
- From the third lap on, it has only been read in the code.
- We have not played with a joystick.
- It has not been tested on a real MSX.
