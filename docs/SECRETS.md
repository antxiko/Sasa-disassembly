# Secrets

## Chance always comes out the same

When the game has to decide something at random, such as which side an enemy comes from, it draws no lots. It reads the next number from **a list of 65**, `lista_del_azar` (0x8ECA), always in the same order.

You can tell by playing. Our program, which always does the same thing in the same situation, died **four times in a row in the second factory, all four at interrupt 140** of the scene.

In other words, the scenes can be learned by heart.

## Letters that are colours

At the start it loads 95 characters, but only 57 are drawn. The rest are taken from the bytes that follow, which are **the colour table**. They stay in video memory as scribbles nobody uses.

## A character written by hand

The last bytes of the cartridge say `08080808001C22221C`. That isn't data: it is **text**, the hexadecimal digits of a drawing eight lines high. Nothing reads it.

## The same people as Candoo Ninja

Mass Tael Ltd also made [Candoo Ninja](https://antxiko.github.io/CandooNinja-disassembly/), for ASCII, in the same year.
