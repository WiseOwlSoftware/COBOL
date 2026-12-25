      *>--- conformance-case
      *> id: absolute-lines-with-the-same-integer-85
      *> rules: [1985-SR-XIII.3.15.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: absolute-lines-ascending-then-relative-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR4: "successive absolute LINE NUMBER
      *> clauses must specify integers that are in ascending order."
      *> The third integer is equal to the second. The items of the
      *> two lines have different columns. Fails if a compiler
      *> refuses only an integer less than the one before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607EQF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607EQF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE-1 TYPE DE.
           02  LINE 5.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE 9.
               03  COLUMN 1 PIC X VALUE "B".
<<         02  LINE 9.
               03  COLUMN 5 PIC X VALUE "C".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
