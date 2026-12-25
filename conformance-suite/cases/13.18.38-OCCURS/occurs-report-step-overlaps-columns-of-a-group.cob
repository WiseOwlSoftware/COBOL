      *>--- conformance-case
      *> id: occurs-report-step-overlaps-columns-of-a-group
      *> rules: [SR-13.18.38.3-26, 2014-SR-13.18.38.2-26,
      *>     2002-SR-13.16.36.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-report-step-overlaps-columns-of-a-group-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR26: "The value of integer-3 shall be
      *> sufficient to prevent the overlapping of any line (in the case
      *> of vertical repetition) or column (in the case of horizontal
      *> repetition) of any two consecutive repetitions of the
      *> associated report item." The repeated item is a group with the
      *> columns 1, 3 and 4. A STEP of 3 puts the A of the second
      *> repetition in column 4, where the first one has a B. Each item
      *> alone is narrower than the step, so the test fails if
      *> integer-3 is compared with the width of one elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRSTG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrstg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE LINE PLUS 1.
<<         02  OCCURS 2 TIMES STEP 3.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC XX VALUE "BB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
