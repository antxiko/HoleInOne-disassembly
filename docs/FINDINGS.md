# Findings

## The eighteen holes are one single map

The eighteen screens are not eighteen separate backdrops. They are windows onto
one course of **20 × 415 cells**, stacked with hole 1 at the southern end and
hole 18 at the northern one, and two consecutive holes **share one row**: the
top row of hole *n* is the bottom row of hole *n*+1.

This was spotted by [theNestruo](https://github.com/theNestruo), in issue #1.
It is measured here, and the measurement is what `tests/test_campo_continuo.py`
guards:

| compared rows | cells equal, of 20 |
|---|---|
| the shared row (top of *n* / bottom of *n*+1) | **70.9 %** |
| two adjacent rows *within* one hole — the baseline | 41.6 % |
| two rows of one hole that do not touch | 21.0 % |
| stacked the other way round — what this site published first | **35.9 %** |

The baseline that matters is the middle one. A shared row has to look more alike
than any two rows that merely sit next to each other, and it does, in all
seventeen joins taken one by one. Stacking the other way does not just score
lower: it scores *below* rows picked at random from the same hole.

The overlap is exactly one row. Trying overlaps of one to six rows, one wins in
all seventeen pairs.

There is not a single coordinate anywhere in a hole's script — the continuity is
drawn, not computed. The direction comes from the game itself: all eighteen tees
sit in the top rows and all eighteen flags in the bottom ones, so every hole is
played north to south and the course is walked south to north.

**A note on how this went wrong the first time.** The original answer to that
issue reported 7.2 cells matching out of 20 and called the premise unfounded.
That number was right and the reading was backwards: it compared the *bottom* of
hole *n* against the *top* of hole *n*+1, which is the stack upside down. The
issue had said "bottom to top" plainly enough.

## A hole's header is its palette

Every map starts with three bytes the cartridge copies to 0xE451. In the script,
a `0x3n`, `0x4n` or `0x5n` byte repeats one of those three *n*+1 times.

What links the two is an offset of three: the index comes from the opcode's high
nibble, and the table it reads from starts at **0xE44E**, three bytes before the
header. So 3, 4 and 5 land right on it. There is no palette table anywhere;
there is an offset that makes the hole's header *be* the palette.

## Par and length live inside the map

There is no hole card either. The **par** is told by the tile that draws the
tee: 0xD9 is a par 3, 0xDD a par 4 and 0xE3 a par 5, and the interpreter takes
the chance to note where it falls and put the ball there. The **length** is
three ASCII digits stuck behind the 0x21 that closes the map, and the scoreboard
writes them out as they are with an 'm' beside them.

Add the eighteen up and you get par 72 and 6,430 metres.

## One pattern table for all three thirds

The MSX's SCREEN 2 is three independent thirds: for all three to hold the same
thing you have to write it three times. 0x9505 makes the six calls - three of
patterns and three of colour - but **0x9834 sets `DE=0xB324` again on every
one**, so all three decompress the same source. The game's entire pattern table
is 1,613 compressed bytes.

## The wordmark is loaded by entering halfway into an instruction

0x9505 is an `or 0AFh`, that is, the two bytes `F6 AF`. Call there and A comes
out non-zero, the Z flag goes clear, and the six calls that follow load the long
tables: the course.

But 0x8829 does not call 0x9505, it calls **0x9506**, the second byte of that
same instruction. And `0xAF` on its own is `xor a`. So entering there runs the
operand as an instruction, zeroes A and **sets the Z flag**, and the six calls
load two short tables instead.

One two-byte instruction that is two different instructions depending on where
you come in, and each entry picks a set of tables. The short ones write 112
bytes - fourteen tiles, 0x10 to 0x1D - on top of what was already there: they
are the letters of HOLE IN ONE.

## The wordmark's two tables overrun by eight bytes

They fall short: they give 104 of the 112 bytes that have to be written. Since
the decompressor stops on the VRAM pointer and not on the source, it keeps
reading whatever comes next. The last eight bytes of tile 0x1D come from the
colour table's header, and the colour table's own come from the start of the
code at 0xBE0D.

All sixteen bytes sit like that in the emulator's VRAM. And it never shows,
because nothing names tile 0x1D: the wordmark's two halves stop at 0x1C.

## The greens use exactly the tiles the wordmark overwrites

The three putting greens are drawn with tiles 0x10 to 0x1F - the fourteen the
wordmark overwrites, plus two. The eighteen holes, on the other hand, do not
name a single one of that range.

That is why the cartridge can leave the wordmark in place for the whole round
without reloading anything - checked: the pattern and colour tables come out
identical to the title's across six dumps with the game running - and only has
to bring the long tables back when it is time to putt.

## Ten columns for the scoreboard, twenty for the course

0x9571 writes ten cells per row and skips twenty-two, twenty-four times over: the
panel fills columns 1 to 10. 0x9A66 dumps the hole's 480 cells as twenty columns
by twenty-four rows from 0x180B, which is column 11. Neither half is drawn
centred, so they never collide.
