      *>--- conformance-case
      *> id: c13d-occurs-report-depending-followed
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>     2002-SR-13.16.36.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-report-depending-followed-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR27: an entry with OCCURS DEPENDING may be
      *> followed within its report group only by entries subordinate
      *> to it. The second COLUMN entry is not subordinate to the
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D439.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d439.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING N STEP 2
                   VALUE "A".
               03  COLUMN 10 PIC X VALUE "Q".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
