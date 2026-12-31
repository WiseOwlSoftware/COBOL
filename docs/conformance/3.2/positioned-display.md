---
cells: ["`positioned-display`", "`DISPLAY` of a literal or a data item at a screen position: `(line, column)` before the operand, or `AT llcc`, `LINE n`, `COLUMN n`, `POSITION n` after it, with attributes; and `DISPLAY ERASE`", "Micro Focus and GnuCOBOL", "flagged", "a screen item of the SCREEN SECTION (§2023:14.9.11.2)"]
---
**The statement runs on the screen of the SCREEN SECTION**, so everything [§5](#5-optional-elements-annex-a4) and the determinations of the screen say holds for it: the terminal, the colors, the cut at the right edge, ON EXCEPTION, and
what happens without a terminal. With standard output redirected nothing of the statement is written there, as nothing of a screen is.

- **Position.** `AT 0510` is line 5 column 10, `AT 005010` the same with three digits each; an item after AT has four or six digits. `LINE` without `COLUMN` is column 1 and `COLUMN` without `LINE` is line 1. An operand with no
  position goes on where the one before it ended, and the first one at the cursor, as does `AT 0000`; a line of 0 is the next line and a column of 0 the next column (Micro Focus' rule).
- **Several operands** before one position are shown one after another from it, each with the attributes that follow. GnuCOBOL shows them all at the same place, so that only the last is seen.
- **Attributes**: HIGHLIGHT, LOWLIGHT, REVERSE-VIDEO (REVERSE, REVERSED), BLINK, UNDERLINE, BELL (BEEP), FOREGROUND-COLOR and BACKGROUND-COLOR with a number from 0 to 7. They are the operand's and end with it. An option of ACCEPT is
  accepted and does nothing; so does NO ADVANCING.
- **Clearing** comes before the operand is shown: `BLANK SCREEN`, `BLANK LINE`, `ERASE EOL` and `ERASE EOS` (or `ERASE` alone) as in a screen description. `DISPLAY ERASE` and `DISPLAY (n, m) ERASE` clear from the cursor or the position to the
  end of the screen.
- **What is shown** of an operand is what DISPLAY without a position shows of it, for a number too. GnuCOBOL shows the digits of a number without its sign and decimal point.

No word is reserved for the statement. A word above that the program declares is the program's item, so `DISPLAY A HIGHLIGHT` with an item of that name displays two items; and a statement whose first operand is a screen-name is the
standard's. A position that is no position (three digits, two positions for one operand, an item that is no integer) and a color that is none are COBOL9851. Not supported, and refused: `COLOR n`, `SIZE`, `UPPER`, `LOWER` and the positions
relative to the cursor (`LINE PLUS n`).
