      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-10
      *> rules: [2002-SR-8.4.2.2.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR10 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite portability rule: never DISPLAY an unedited numeric item.
      *> DISPLAY N shows PIC 9 N, whose device form is the implementor's
      *> (14.9.11.4 GR1); MOVE it to numeric-edited; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "AABBCC".
          05 ENT PIC XX OCCURS 3 TIMES.
       01 N PIC 9 VALUE 0.
       01 N-ED PIC Z.
       PROCEDURE DIVISION.
           PERFORM FUNCTION ABS (-2) TIMES
               ADD 1 TO N
           END-PERFORM
           DISPLAY ENT (FUNCTION ABS (-3))
           MOVE N TO N-ED
           DISPLAY N-ED
           STOP RUN.
