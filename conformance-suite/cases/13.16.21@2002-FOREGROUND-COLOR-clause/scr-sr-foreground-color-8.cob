*>--- conformance-case
*> id: scr-sr-foreground-color-8
*> rules: [2002-SR-13.16.21.2-2, 2014-SR-13.18.23.2-2, SR-13.18.23.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-foreground-color-8-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.2 SR2: "Integer-1 shall have a value in the range of 0 to 7." A refusal: the integer of the
*> FOREGROUND-COLOR clause is 8, the first value beyond the range. Nothing else in the program is wrong. A compiler
*> that accepts it fails.
*> The later texts have the same rule: §2014:13.18.23.2 SR2, §2023:13.18.23.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX016.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR 8 VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
