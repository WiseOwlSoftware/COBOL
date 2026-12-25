      *>--- conformance-case
      *> id: line-clause-two-levels-below-a-line-clause-85
      *> rules: [1985-SR-XIII.3.15.3-2, 1985-SR-XIII.3.9.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: line-clause-two-levels-below-a-line-clause-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR2: "an entry that contains a LINE NUMBER
      *> clause must not contain a subordinate entry that also
      *> contains a LINE NUMBER clause." §1985:XIII.3.9.3 SR9 says
      *> the same. The entry of level 01 has such a clause, and so
      *> has the entry of level 03; the one between them has none.
      *> Fails if a compiler looks only at the immediate superior.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607LLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607LLF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE-1 TYPE DE LINE 5.
           02  USAGE IS DISPLAY.
<<             03  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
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
