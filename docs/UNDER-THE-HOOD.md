# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 9,741 bytes |
| Data | 6,643 bytes |
| Instructions | 4,091 |
| Commented | 1,845, 45.1% |
| Routines and labels | 512 |
| sha1 of the dump | `e767c0239b79821463fa42f2c1989d3fd1b4b868` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, in Spanish, 111 are written by hand, besides the names of the routines; the rest say which variable, which part of the sprite or which routine is involved.

## Everything inside the interrupt

`interrupcion` (0x81D4) is the whole game: the main program just goes round doing nothing.

And it doesn't go back through the BIOS. To take control, the start-up fills the system hooks with zeros, which on the Z80 are the instruction "do nothing", and puts a jump at the end. The BIOS calls the first hook and **slides along the zeros** until it gets there. Then the game throws away the eleven pairs of registers the BIOS had left on the stack.

## Four games in one

The four scenes share the routines, but they don't behave the same. At the start of each one, **eleven jumps** are copied to memory, saying how to shoot, how the recoil pushes, what happens when you hit an enemy... Each scene's turn is a list of calls:

| Scene | Routine |
|---|---|
| The air | `vuelta_aire` |
| The factory | `vuelta_fabrica` |
| The sea | `vuelta_mar` |
| The room | `vuelta_sala` |

## The recoil

Twelve steps, shorter and slower each time: 3, 3, 2, 2, 2, 1, 1... In the room they are all the same, because nothing slows you down.

## More than four on a line

An MSX can only draw four sprites on the same line. When the chip reports that it has left one out, the game **changes the order** next time, so that it isn't always the same one missing. The gunman always goes first.

## The drawings

![the sprites](imagenes/sprites.png)

*The seventy-five sprites in the ROM. Those facing the other way are made by turning them round.*

## What has been checked

- The four scenes, cleared with the keys on our emulator.
- The business of chance, in the second factory.
- We have not played with two players or with a joystick.
- It has not been tried on a real MSX.
