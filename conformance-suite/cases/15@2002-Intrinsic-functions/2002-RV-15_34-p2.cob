      *>--- conformance-case
      *> id: 2002-RV-15_34-p2
      *> rules: [2002-RV-15.34-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.34 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(8) VALUE "ABCDEFGH".
       01 WS-TAB.
          05 WS-EL PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQRS" TO WS-TAB
           DISPLAY WS-STR(FUNCTION FACTORIAL(3):FUNCTION INTEGER(2.5))
           DISPLAY WS-EL(FUNCTION INTEGER-OF-DAY(1601002))
           DISPLAY WS-STR(FUNCTION INTEGER-OF-DATE(16010103):1)
           STOP RUN.
