# The sound

| | |
|---|---|
| The title | <audio controls src="audio/titulo.mp3"></audio> |
| The game starts | <audio controls src="audio/salida.mp3"></audio> |
| The game, looping | <audio controls src="audio/partida.mp3"></audio> |
| You have won | <audio controls src="audio/ganar.mp3"></audio> |
| You have lost | <audio controls src="audio/perder.mp3"></audio> |
| You break a railing or open a way | <audio controls src="audio/ruido_abrir.mp3"></audio> |
| A fight, each step | <audio controls src="audio/ruido_pelear.mp3"></audio> |
| A skull | <audio controls src="audio/ruido_caer.mp3"></audio> |

## Two that never play

They are in the ROM and no routine plays them:

| | |
|---|---|
| | <audio controls src="audio/ruido_sin_uso_1.mp3"></audio> |
| | <audio controls src="audio/ruido_sin_uso_2.mp3"></audio> |

The noises are very short because the music cuts them: when the next note comes, 13 interrupts later at most, it sets its own voices again and switches the noise one off.

*Recorded from the cartridge on our emulator, with its own routine. The noises are on their own, with no music underneath. Nobody has compared them by ear with an MSX.*
