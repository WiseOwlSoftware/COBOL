      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-5-legal
      *> rules: [2002-SR-13.16.55.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR5 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT-T TYPEDEF PIC 9(3).
       01 REC.
          05 A TYPE AMOUNT-T.
          05 B TYPE AMOUNT-T.
       PROCEDURE DIVISION.
           MOVE 123 TO A
           MOVE 7 TO B
           DISPLAY A
           DISPLAY B
           DISPLAY REC
           COMPUTE A = A + B
           DISPLAY REC
           STOP RUN.
