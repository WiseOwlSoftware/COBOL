*>--- conformance-case
*> id: pb9186-signed-constant-as-occurs-control
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The legal twin of pb9186-signed-constant-as-occurs: literal-1 of K is 5, without a sign, and a constant-name "may be
*> used anywhere that a format specifies a literal of the class and category of constant-name-1" (§2023:13.10.3 SR2). The
*> table has five elements, and the fifth holds E.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186BC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 5.
01 G.
   05 A PIC X OCCURS K.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABCDE" TO G
    DISPLAY "[" A (5) "]"
    STOP RUN.
