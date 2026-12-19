      *>--- conformance-case
      *> id: 2002-GR-15-3
      *> rules: [2002-GR-15-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15 GR3 (Intrinsic functions). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-R PIC 9(3) VALUE 0.
       01 WS-L PIC 9(3) VALUE 0.
       01 WS-S PIC X(5) VALUE "abcde".
       01  WS-R-E PIC ZZ9.
       01  WS-L-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION MAX (WS-A 7 30)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION MIN (WS-A, 7, 30)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           DISPLAY FUNCTION UPPER-CASE (WS-S)
           DISPLAY FUNCTION REVERSE (WS-S)
           COMPUTE WS-L = FUNCTION LENGTH (WS-S)
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           STOP RUN.
