      *>--- conformance-case
      *> id: 2002-AR-15_2-p2-legal
      *> rules: [2002-AR-15.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Arguments may be required to have a certain class...; the test
      *> DISPLAYs WS-R, an unedited numeric item (PIC 9(3)), whose
      *> display form the portability rules exclude; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGTYP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "abc".
       01 WS-N PIC 9(3) VALUE 17.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(WS-A)
           COMPUTE WS-E = FUNCTION MOD(WS-N, 5)
           DISPLAY WS-E
           COMPUTE WS-E = FUNCTION MIN(WS-N, 9, 12)
           DISPLAY WS-E
           STOP RUN.
