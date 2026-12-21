      *>--- conformance-case
      *> id: 2002-RV-15_55_3-1-2
      *> rules: [2002-RV-15.55.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.3 RV1 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVC31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(31).
       01  WS-E PIC Z(30)9.
       01  WS-M PIC 9(25)V9(6).
       01  WS-F PIC Z(24)9.9(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL-C("$1234567890123456789012345678901")
             TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           MOVE FUNCTION NUMVAL-C("1234567890123456789012345.678901 ")
             TO WS-M
           MOVE WS-M TO WS-F
           DISPLAY WS-F
           STOP RUN.
