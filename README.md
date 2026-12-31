# Sasa - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Sasa** (Mass Tael Ltd / ASCII, 1983) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 9,741 bytes of code and 6,643 of named data; not one byte unassigned.
- **45.1 %** of the instructions commented, 512 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The four scenes, each one played: [THE SCENES](docs/THE-SCENES.md).
- Why the same thing always happens: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Sasa-disassembly/>
(in Spanish: <https://antxiko.github.io/Sasa-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `sasa.rom` (sha1 `e767c023...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
