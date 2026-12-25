      *>--- conformance-case
      *> id: suite85-line-entry-level-49
      *> rules: [1985-SR-XIII.3.9.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: suite85-line-entry-level-49-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR3: "In format 2 the level-number may be any
      *> integer from 02 to 48 inclusive." The marked entry is a
      *> format 2 entry, with no PICTURE clause, and has level 49. SR3
      *> gives 49 to format 3 alone, whose entries "must define
      *> elementary data items" (SR4d), as the first entry does. No
      *> level-number is left for an entry subordinate to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85RG2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s85rg2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           49  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
<<         49  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
