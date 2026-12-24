      *>--- conformance-case
      *> id: pb9101-inspect-before-page-counter
      *> rules: [2014-GR-8.4.2.15.3-1, GR-8.4.3.15.4-1,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9101. Each other identifier of INSPECT, the
      *> counter of the tally apart, is an elementary item "described
      *> implicitly or explicitly as usage display or national"
      *> (§2014:14.9.21.2 SR2). PAGE-COUNTER and LINE-COUNTER are
      *> unsigned binary integers of 32 bits (determination
      *> D-COUNTER-REGISTERS), so INSPECT refuses them as it refuses
      *> a declared BINARY item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9101Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb9101q.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  X PIC X(10) VALUE "0000000001".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           INSPECT X TALLYING N FOR CHARACTERS
               BEFORE INITIAL PAGE-COUNTER
           STOP RUN.
