*>--- conformance-case
*> id: pb9186-signed-constant-as-picture
*> rules: [SR-13.18.40.3-6, 2014-SR-13.18.40.2-6, 2002-SR-13.16.38.2-7]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_38_2-7
*> source-format: free
*>---
*> §2023:5.5 1) (§2014:5.5 1), §2002:5.4 1)): an integer-n "shall be unsigned". The effect of the constant-name is "as if
*> literal-1 ... were written where constant-name-1 is written" (§2023:13.10.4 GR1, §2014:13.10.3 GR1, §2002:13.9.3 GR1), and
*> literal-1 of K is +5, with a sign. The integer in parentheses of a PICTURE character-string is unsigned too (§2023:13.18.40.3 SR6, §2014:13.18.40.2 SR6, §2002:13.16.38.2 SR7).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186A.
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
01 A PIC X(K). *> <<
PROCEDURE DIVISION.
MAIN.
    DISPLAY "X"
    STOP RUN.
