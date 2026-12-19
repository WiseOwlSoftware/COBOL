      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-7-legal
      *> rules: [2002-SR-13.16.55.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR7 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR7: a
      *> level 77 item's type-name-1 shall be an elementary item. The
      *> test DISPLAYs W-AMT, an unedited numeric PIC 9(3) item, which
      *> the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T IS TYPEDEF PIC 9(3).
       77 W-AMT TYPE AMT-T.
       01 W-OUT PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 1234 TO W-AMT
           MOVE W-AMT TO W-OUT
           DISPLAY W-OUT
           ADD 5 TO W-AMT
           MOVE W-AMT TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
