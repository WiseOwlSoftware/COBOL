      *>--- conformance-case
      *> id: pb1261-report-depending-not-global
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>    2002-SR-13.16.36.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1261-report-depending-not-global-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR18, for a report group entry (format 3):
      *> "If the OCCURS clause is specified in an entry subordinate
      *> to one containing the GLOBAL clause, data-name-1, if
      *> specified, shall be a global name and shall reference a data
      *> item that is described in the same data division." The
      *> report R1 has the GLOBAL clause, and N is a local name.
      *> Fails if the compiler asks this under a data description
      *> entry only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261NRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1261nrd.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 GLOBAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
