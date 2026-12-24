      *>--- conformance-case
      *> id: pb9100-set-address-of-linage-counter
      *> rules: [SR-8.4.3.14.3-1, 2014-SR-8.4.2.14.2-1,
      *>    2014-SR-14.9.35.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. SET ADDRESS OF gives an address to a based
      *> item (§2014:14.9.35.2 SR18). LINAGE-COUNTER has no data
      *> description entry, so no BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91007.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb91007.rpt".
           SELECT PRF ASSIGN TO "pb91007.prn".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       FD  PRF LINAGE IS 20 LINES.
       01  PRR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  PT USAGE POINTER.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           SET ADDRESS OF LINAGE-COUNTER TO PT
           STOP RUN.
