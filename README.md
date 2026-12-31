# Bokosuka Wars - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Bokosuka Wars** (ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 5,085 bytes of code and 11,299 of named data; not one byte unassigned.
- **44.1 %** of the instructions commented, 246 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole map, 600 columns of it: [THE MAP](docs/THE-MAP.md).
- The king can win alone: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/BokosukaWars-disassembly/>
(in Spanish: <https://antxiko.github.io/BokosukaWars-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `bokosuka.rom` (sha1 `e5171c36...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
