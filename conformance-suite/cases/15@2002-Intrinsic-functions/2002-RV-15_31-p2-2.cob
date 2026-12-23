      *>--- conformance-case
      *> id: 2002-RV-15_31-p2-2
      *> rules: [2002-RV-15.31-p2, 2014-RV-15.6-T22.27,
      *>    2014-RV-15.33-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.31 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4) VALUE 0.
       01 RE PIC Z(3)9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION FACTORIAL (3))
           MOVE R TO RE
           DISPLAY RE
           COMPUTE R = FUNCTION MOD (FUNCTION FACTORIAL (4) 5)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
