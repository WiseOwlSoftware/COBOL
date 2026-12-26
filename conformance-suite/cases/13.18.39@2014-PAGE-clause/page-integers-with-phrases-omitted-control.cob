      *>--- conformance-case
      *> id: page-integers-with-phrases-omitted-control
      *> rules: [2014-SR-13.18.39.2-6, 2002-SR-13.16.37.2-6,
      *>    SR-13.18.39.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_39_2-6 and of
      *> page-last-detail-over-limit-without-footing: HEADING 5, LAST
      *> DETAIL 8 and the page limit 9 are in ascending order, and the
      *> phrases between them are omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3PGAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P7S3PG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT 9 HEADING 5 LAST DETAIL 8.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TRANSLATED".
           STOP RUN.
