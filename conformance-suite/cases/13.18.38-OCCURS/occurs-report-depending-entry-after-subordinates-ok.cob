      *>--- conformance-case
      *> id: occurs-report-depending-entry-after-subordinates-ok
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>    2002-SR-13.16.36.2-24]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> occurs-report-depending-entry-after-subordinates: the last
      *> entry is taken away, so only a subordinate entry follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRFSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrfsc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE LINE PLUS 1.
           05  OCCURS 1 TO 3 TIMES DEPENDING ON N.
               10  COLUMN PLUS 2 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
