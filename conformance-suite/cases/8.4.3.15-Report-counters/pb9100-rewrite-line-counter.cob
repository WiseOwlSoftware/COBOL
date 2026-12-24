      *>--- conformance-case
      *> id: pb9100-rewrite-line-counter
      *> rules: [2014-SR-8.4.2.15.2-1, SR-8.4.3.15.3-1,
      *>    2014-SR-14.9.33.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. Record-name-1 of REWRITE is the name of a
      *> logical record in the file section (§2014:14.9.33.2 SR1).
      *> LINE-COUNTER is an integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB910010.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb910010.rpt".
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
           REWRITE LINE-COUNTER
           STOP RUN.
