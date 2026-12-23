      *>--- conformance-case
      *> id: 2014-AR-15_74_2-2
      *> rules: [2014-AR-15.74.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.74.2 AR2 (SECONDS-FROM-FORMATTED-TIME function). A
      *> refusal: the rule forbids line 12 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1631 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r25 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6)V99.
       01 E PIC ZZZZZ9.99.
       01 D PIC X(8) VALUE "20230101".
       01 T PIC X(6) VALUE "123456".
       01 N PIC N(6) VALUE N"123456".
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "YYYYMMDD" D)
           STOP RUN.
