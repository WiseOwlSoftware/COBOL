      *>--- conformance-case
      *> id: 2002-RV-15_15-p2
      *> rules: [2002-RV-15.15-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.15 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9999.
       01 D PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ANNUITY (0, 4) * 2
           MOVE R TO D
           DISPLAY D
           COMPUTE R = FUNCTION E
           MOVE R TO D
           DISPLAY D
           COMPUTE R = FUNCTION PI - 3
           MOVE R TO D
           DISPLAY D
           STOP RUN.
