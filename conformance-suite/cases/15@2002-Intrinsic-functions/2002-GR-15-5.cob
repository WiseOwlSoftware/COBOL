      *>--- conformance-case
      *> id: 2002-GR-15-5
      *> rules: [2002-GR-15-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15 GR5 (Intrinsic functions). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> MOD(17,5) returns 17 - 5*INTEGER(17/5) = 2, so 2+10 = 12; but
      *> DISPLAY of unedited numeric WS-N breaks the portability rule
      *> (device form is the implementor's); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 99 VALUE 0.
       01 WS-E   PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-N = FUNCTION MOD(17, 5) + 10
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
