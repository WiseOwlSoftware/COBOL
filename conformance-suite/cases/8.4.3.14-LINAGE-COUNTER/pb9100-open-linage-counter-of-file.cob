      *>--- conformance-case
      *> id: pb9100-open-linage-counter-of-file
      *> rules: [SR-8.4.3.14.3-3, 2014-SR-8.4.2.14.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. OPEN names a file. The file-name of
      *> LINAGE-COUNTER OF PRF qualifies the register; the operand is
      *> the register.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB910012.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb910012.rpt".
           SELECT PRF ASSIGN TO "pb910012.prn".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       FD  PRF LINAGE IS 20 LINES.
       01  PRR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT LINAGE-COUNTER OF PRF
           STOP RUN.
