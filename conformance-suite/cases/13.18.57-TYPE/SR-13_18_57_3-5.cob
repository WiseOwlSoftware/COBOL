      *>--- conformance-case
      *> id: SR-13_18_57_3-5
      *> rules: [SR-13.18.57.3-5, 2014-SR-13.18.57.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR5 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-T TYPEDEF PIC 9(3).
       01 TXT-T TYPEDEF PIC X(3).
       01 REC.
          05 AMT TYPE NUM-T.
          05 NAM TYPE TXT-T.
       PROCEDURE DIVISION.
           MOVE 42 TO AMT
           MOVE "ABC" TO NAM
           DISPLAY AMT
           DISPLAY REC
           STOP RUN.
