      *>--- conformance-case
      *> id: 2002-GR-15_1-2
      *> rules: [2002-GR-15.1-2, 2014-GR-15.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE B = FUNCTION BOOLEAN-OF-INTEGER(5 4) B-AND B"0110"
           IF B = B"0100"
               DISPLAY "0100"
           ELSE
               DISPLAY "WRONG VALUE"
           END-IF
           IF FUNCTION LENGTH (FUNCTION BOOLEAN-OF-INTEGER (5 4)) = 4
               DISPLAY "FOUR POSITIONS"
           ELSE
               DISPLAY "WRONG LENGTH"
           END-IF
           STOP RUN.
