      *>--- conformance-case
      *> id: pb9100-allocate-line-counter
      *> rules: [2014-SR-8.4.2.15.2-1, SR-8.4.3.15.3-1,
      *>    2014-SR-14.9.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. ALLOCATE names a based item or a number of
      *> characters (§2014:14.9.3.2 SR1). LINE-COUNTER has no data
      *> description entry, so no BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91008.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb91008.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ALLOCATE LINE-COUNTER
           STOP RUN.
