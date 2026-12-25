      *>--- conformance-case
      *> id: 2014-SR-13_18_28_2-1-ok
      *> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
      *>    2002-SR-13.16.26.2-1, 1985-SR-XIII.3.13.3-1, SR-13.15.3-11]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_28_2-1: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2FFE55843.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "d28.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-F REPORT IS R.
       WORKING-STORAGE SECTION.
       01 WA PIC X VALUE "A".
       REPORT SECTION.
       RD R.
       01 DA TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X SOURCE WA GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "OK"
           STOP RUN.
