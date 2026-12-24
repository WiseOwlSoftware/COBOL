      *>--- conformance-case
      *> id: pb9100-set-object-and-page-counter-to-null
      *> rules: [2014-SR-8.4.2.15.2-1, SR-8.4.3.15.3-1,
      *>    2014-SR-14.9.35.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. Every receiving operand is asked: OB is of
      *> class object and PAGE-COUNTER is of class numeric
      *> (§2014:14.9.35.2 SR8, §2014:8.4.2.15.3 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91005.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb91005.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  OB USAGE OBJECT REFERENCE.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           SET OB PAGE-COUNTER TO NULL
           STOP RUN.
