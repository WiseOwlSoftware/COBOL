      *>--- conformance-case
      *> id: RV-15_70_4-2
      *> rules: [RV-15.70.4-2, RV-15.6-T21.64]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.70.4 RV2 (ORD function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. MYCOMP
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS MY-NAT.
       SPECIAL-NAMES.
           ALPHABET MY-NAT FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN-A PIC N VALUE N"A".
       01 WN-B PIC N VALUE N"B".
       01 WN-C PIC N VALUE N"C".
       01 RES  PIC 9(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD(WN-C) TO RES
           DISPLAY RES
           MOVE FUNCTION ORD(WN-B) TO RES
           DISPLAY RES
           MOVE FUNCTION ORD(WN-A) TO RES
           DISPLAY RES
           STOP RUN.
