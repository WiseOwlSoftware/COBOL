      *>--- conformance-case
      *> id: 2002-RV-15_36-p2
      *> rules: [2002-RV-15.36-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.36 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB VALUE "VWXYZ".
          05 WS-EL PIC X OCCURS 5 TIMES.
       01 D PIC 9(3)V99.
       PROCEDURE DIVISION.
           DISPLAY WS-EL(FUNCTION INTEGER-OF-DATE(16010103))
           MOVE FUNCTION INTEGER-OF-DATE(16010102) TO D
           DISPLAY D
           STOP RUN.
