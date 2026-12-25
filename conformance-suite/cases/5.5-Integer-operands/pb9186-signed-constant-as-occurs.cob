*>--- conformance-case
*> id: pb9186-signed-constant-as-occurs
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb9186-signed-constant-as-occurs-control
*> source-format: free
*>---
*> §2023:5.5 1) (§2014:5.5 1), §2002:5.4 1)): an integer-n "shall be unsigned". The effect of the constant-name is "as if
*> literal-1 ... were written where constant-name-1 is written" (§2023:13.10.4 GR1, §2014:13.10.3 GR1, §2002:13.9.3 GR1), and
*> literal-1 of K is +5, with a sign. The marked line has K for integer-2 of the OCCURS clause. Fails if the sign is
*> checked on a written literal only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS +5.
01 G.
   05 A PIC X OCCURS K. *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABCDE" TO G
    DISPLAY "[" A (5) "]"
    STOP RUN.
