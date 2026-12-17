      *>--- conformance-case
      *> id: 2002-RV-15_26-p2
      *> rules: [2002-RV-15.26-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ITEM PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF (FUNCTION NATIONAL-OF ("AB"))
               TO X-ITEM
           IF X-ITEM = "AB"
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD"
           END-IF
           STOP RUN.
