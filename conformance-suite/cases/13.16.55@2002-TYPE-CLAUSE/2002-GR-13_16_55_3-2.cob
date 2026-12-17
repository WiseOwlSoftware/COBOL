      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-2
      *> rules: [2002-GR-13.16.55.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR2 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF.
          05 FIRST-PART PIC X(3).
          05 SECOND-PART PIC X(2).
       01 REC.
          05 INNER TYPE PAIR-T.
       PROCEDURE DIVISION.
           MOVE "ABC" TO FIRST-PART OF INNER
           MOVE "DE" TO SECOND-PART OF REC
           DISPLAY FIRST-PART OF INNER
           DISPLAY SECOND-PART OF INNER
           DISPLAY INNER
           STOP RUN.
