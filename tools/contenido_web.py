#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Sasa'
EDITOR = 'Mass Tael Ltd'
ANIO = 1983
REPOSITORIO = 'https://github.com/antxiko/Sasa-disassembly'
SHA1 = 'e767c0239b79821463fa42f2c1989d3fd1b4b868'
TAM = 16384
CODIGO = 9741
DATOS = 6643
RUTINAS = 512
INSTRUCCIONES = 4091
COMENTARIOS = 1845


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Sasa</em> es un juego de Mass Tael Ltd y ASCII de 1983 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Sasa</em> is a 1983 Mass Tael Ltd and ASCII game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Sasa - desensamblado comentado',
        'claim': 'Un tirador que solo se mueve <b>con el retroceso de su arma</b>: para ir a la derecha dispara a la izquierda. '
                 'Cuatro escenas, y un azar que <b>sale siempre igual</b>.',
        'ficha': ['<b>ASCII, 1983</b>', 'de <b>Mass Tael Ltd</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>e767c023...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Sasa - commented disassembly',
        'claim': 'A gunman who only moves <b>with the recoil of his gun</b>: to go right he shoots left. Four scenes, and a '
                 'chance that <b>always comes out the same</b>.',
        'ficha': ['<b>ASCII, 1983</b>', 'by <b>Mass Tael Ltd</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>e767c023...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the gun, the bullets and the points',
   'el arma, las balas y los puntos'),
  ('THE-SCENES.html',
   'LAS-ESCENAS.html',
   'The scenes',
   'Las escenas',
   'the air, the factory, the sea and the room',
   'el aire, la f&aacute;brica, el mar y la sala'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'sixteen noises and tunes, in MP3',
   'diecis&eacute;is ruidos y m&uacute;sicas, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', "the chance that isn't", 'el azar que no lo es')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'vueltas.png'
