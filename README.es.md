# Sasa - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Sasa** (Mass Tael Ltd / ASCII, 1983) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 9.741 bytes de código y 6.643 de datos con nombre; ni un byte sin asignar.
- **45,1 %** de las instrucciones comentadas, 512 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las cuatro escenas, cada una jugada: [LAS ESCENAS](docs/es/LAS-ESCENAS.md).
- Por qué siempre pasa lo mismo: [SECRETOS](docs/es/SECRETOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Sasa-disassembly/es/>
(en inglés: <https://antxiko.github.io/Sasa-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `sasa.rom` (sha1 `e767c023...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
