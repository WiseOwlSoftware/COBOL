      *>--- conformance-case
      *> id: occurs-report-integer-1-negative
      *> rules: [SR-13.18.38.3-16, 2014-SR-13.18.38.2-16,
      *>     2002-SR-13.16.36.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-report-integer-1-of-zero
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR16, FORMATS 2 AND 3: "Integer-1 shall be
      *> greater than or equal to zero and integer-2 shall be greater
      *> than integer-1." The integer-1 of the report item is -1. Fails
      *> if the check is made for a data description entry alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRNEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrneg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  X PIC 9V9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS -1 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
