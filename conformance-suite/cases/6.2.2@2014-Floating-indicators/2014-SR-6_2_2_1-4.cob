      *>--- conformance-case
      *> id: 2014-SR-6_2_2_1-4
      *> rules: [2014-SR-6.2.2.1-4, 2014-SR-6.3.4-2, 2014-SR-6.4.1-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.2.2.1 SR4; §2014:6.3.4 SR2 (Floating indicators). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC 1(8) VALUE B"1100"-
           "0011".
       01 WX PIC 1(8) VALUE BX"A"-
           "5".
       PROCEDURE DIVISION.
           DISPLAY WB
           DISPLAY WX
           STOP RUN.
