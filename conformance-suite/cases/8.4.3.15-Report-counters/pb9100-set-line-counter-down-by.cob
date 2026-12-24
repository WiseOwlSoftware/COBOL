      *>--- conformance-case
      *> id: pb9100-set-line-counter-down-by
      *> rules: [2014-SR-8.4.2.15.2-1, SR-8.4.3.15.3-1,
      *>    2014-SR-14.9.35.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. SET with DOWN BY takes an index-name, a
      *> pointer or a table (§2014:14.9.35.1), never an integer data
      *> item: LINE-COUNTER is one (§2014:8.4.2.15.3 GR1), so the
      *> statement has no format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91003.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb91003.rpt".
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
           SET LINE-COUNTER OF R1 DOWN BY 1
           STOP RUN.
