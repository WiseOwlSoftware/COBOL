      *>--- conformance-case
      *> id: c13d-rgd-condition-sum-counter
      *> rules: [SR-13.15.3-16, 2014-SR-13.15.2-16,
      *>     2002-SR-13.13.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-rgd-condition-sum-counter-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR16: condition-1 shall not reference a sum
      *> counter. PRESENT WHEN reads the sum counter TOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D476.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d476.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  Y PIC X.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC X VALUE "B"
<<                     PRESENT WHEN TOT > 0.
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
               03  TOT COLUMN 1 PIC 9 SUM N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
