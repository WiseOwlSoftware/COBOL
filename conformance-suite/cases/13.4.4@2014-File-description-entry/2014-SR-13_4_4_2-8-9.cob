      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-8-9
      *> rules: [2014-SR-13.4.4.2-8, 2014-SR-14.9.23.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR8 (File description entry). A refusal: the
      *> rule forbids line 27 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2577 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Witness for 2014-SR-13.4.4.2-8: MERGE GIVING names a report
      *> file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPMERGE-GIVING.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "rfs.txt".
           SELECT IN1 ASSIGN TO "rfsi.dat".
           SELECT IN2 ASSIGN TO "rfsj.dat".
           SELECT SW ASSIGN TO "rfsw.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD SW.
       01 SW-REC PIC X(3).
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       M.
           MERGE SW ASCENDING KEY SW-REC
               USING IN1 IN2 GIVING RPF
           STOP RUN.
