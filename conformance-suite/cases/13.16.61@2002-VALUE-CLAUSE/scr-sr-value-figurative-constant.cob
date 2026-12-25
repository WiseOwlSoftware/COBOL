*>--- conformance-case
*> id: scr-sr-value-figurative-constant
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-value-figurative-constant-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.61.2 SR13: "Literal-1 shall not be a figurative constant." A refusal: the VALUE clause of the screen
*> item is the figurative constant SPACES. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX040.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) VALUE SPACES. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
