      *>--- conformance-case
      *> id: 2002-RV-15_38-p2
      *> rules: [2002-RV-15.38-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.38 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT  PIC X(7) VALUE "ABCDEFG".
       01 WS-R     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MOD(FUNCTION LENGTH(WS-TEXT), 4)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION FACTORIAL(FUNCTION INTEGER-PART(4.5))
           DISPLAY WS-R
           DISPLAY WS-TEXT(FUNCTION LENGTH(WS-TEXT):1)
           STOP RUN.
