*>--- conformance-case
*> id: pb9186-signed-constant-as-subscript
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:5.5 1) (§2014:5.5 1), §2002:5.4 1)): an integer-n "shall be unsigned". The effect of the constant-name is "as if
*> literal-1 ... were written where constant-name-1 is written" (§2023:13.10.4 GR1, §2014:13.10.3 GR1, §2002:13.9.3 GR1), and
*> literal-1 of K is +5, with a sign. The integer after an index-name in a subscript is integer-1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186J.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb9186.dat".
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(5).
WORKING-STORAGE SECTION.
01 K CONSTANT AS +5.
01 G.
   05 A PIC X OCCURS 9 INDEXED IX.
PROCEDURE DIVISION.
MAIN.
    SET IX TO 1
    DISPLAY A (IX + K)
    STOP RUN.
