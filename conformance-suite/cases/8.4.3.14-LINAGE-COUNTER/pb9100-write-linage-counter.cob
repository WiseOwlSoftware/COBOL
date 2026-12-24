      *>--- conformance-case
      *> id: pb9100-write-linage-counter
      *> rules: [SR-8.4.3.14.3-1, 2014-SR-8.4.2.14.2-1,
      *>    2014-SR-14.9.47.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. Record-name-1 of WRITE is the name of a
      *> logical record in the file section (§2014:14.9.47.2 SR5).
      *> LINAGE-COUNTER is an integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB91009.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb91009.rpt".
           SELECT PRF ASSIGN TO "pb91009.prn".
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
           WRITE LINAGE-COUNTER
           STOP RUN.
