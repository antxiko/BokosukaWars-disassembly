#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Bokosuka Wars'
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/BokosukaWars-disassembly'
SHA1 = 'e5171c368883de03fc8d75e61bf23d954ec1bba4'
TAM = 16384
CODIGO = 5085
DATOS = 11299
RUTINAS = 246
INSTRUCCIONES = 2474
COMENTARIOS = 1091


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Bokosuka Wars</em> es un juego de ASCII de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Bokosuka Wars</em> is a 1984 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Bokosuka Wars - desensamblado comentado',
        'claim': 'Un rey y <b>50 soldados</b> cruzan <b>600 columnas de mapa</b> contra 180 enemigos. Los combates se deciden '
                 'con un n&uacute;mero al azar, y <b>el rey puede ganar la guerra &eacute;l solo</b>.',
        'ficha': ['<b>ASCII, 1984</b>', 'de <b>K. Sumii</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>e5171c36...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Bokosuka Wars - commented disassembly',
        'claim': 'A king and <b>50 men</b> cross <b>600 columns of map</b> against 180 enemies. Fights are settled by a random '
                 'number, and <b>the king can win the war on his own</b>.',
        'ficha': ['<b>ASCII, 1984</b>', 'by <b>K. Sumii</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>e5171c36...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how you fight, and who is who',
   'c&oacute;mo se pelea y qui&eacute;n es qui&eacute;n'),
  ('THE-MAP.html',
   'EL-MAPA.html',
   'The map',
   'El mapa',
   '600 columns, prisons and the castle',
   '600 columnas, las c&aacute;rceles y el castillo'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'ten tunes and noises, in MP3',
   'diez m&uacute;sicas y ruidos, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'the king wins alone', 'el rey gana solo')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
