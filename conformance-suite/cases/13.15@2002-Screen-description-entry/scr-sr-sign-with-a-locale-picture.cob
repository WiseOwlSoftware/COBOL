*>--- conformance-case
*> id: scr-sr-sign-with-a-locale-picture
*> rules: [2002-SR-13.15.2-9, 2014-SR-13.17.2-9, SR-13.17.3-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-sign-with-a-locale-picture-control
*> requires: [A.4.2, A.4.9]
*> source-format: free
*>---
*> §2002:13.15.2 SR9: "If the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not be
*> specified." A refusal: a screen item has both. Syntax rule 1 of the SIGN clause (§2002:13.16.50.2) forbids it too,
*> and no program avoids that. A compiler that accepts the marked line fails. The later texts have the same rule:
*> §2014:13.17.2 SR9, §2023:13.17.3 SR9.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXLOCS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S9(4)V99 VALUE 12.5.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC +ZZZ9.99 LOCALE SIZE IS 14 SIGN IS LEADING FROM WS-N. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
