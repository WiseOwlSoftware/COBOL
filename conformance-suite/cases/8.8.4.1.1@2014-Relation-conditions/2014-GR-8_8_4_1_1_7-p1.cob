      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_7-p1
      *> rules: [2014-GR-8.8.4.1.1.7-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.7 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT PIC 1(4) USAGE BIT VALUE B"1010".
       01 BD PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01 BN PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 BX2 PIC 1(4) USAGE NATIONAL VALUE B"1011".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF BT = BN DISPLAY "BIT NATIONAL T"
               ELSE DISPLAY "BIT NATIONAL F".
           IF BD = BN DISPLAY "DISPLAY NATIONAL T"
               ELSE DISPLAY "DISPLAY NATIONAL F".
           IF BT = BX2 DISPLAY "BIT OTHER T"
               ELSE DISPLAY "BIT OTHER F".
           IF BD = BX2 DISPLAY "DISPLAY OTHER T"
               ELSE DISPLAY "DISPLAY OTHER F".
           STOP RUN.
