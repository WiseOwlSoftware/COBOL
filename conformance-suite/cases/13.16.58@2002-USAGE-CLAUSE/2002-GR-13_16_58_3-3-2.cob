      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-3-2
      *> rules: [2002-GR-13.16.58.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR3 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
          05 R PIC X(2).
       01 S PIC X VALUE "?"
             VALIDATE-STATUS "E" WHEN ERROR FOR N
             VALIDATE-STATUS "K" WHEN NO ERROR FOR N.
       PROCEDURE DIVISION.
           MOVE "ABC" TO G(1:3)
           VALIDATE G
           DISPLAY "S=" S
           MOVE 123 TO N
           VALIDATE G
           DISPLAY "S=" S
           STOP RUN.
