      *>--- conformance-case
      *> id: SR-5_5-2
      *> rules: [SR-5.5-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:5.5 SR2 (Description techniques). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTCONS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC 9(3) VALUE 17.
       01  B           PIC S9(2) VALUE 5.
       01  R           PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(17 5)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION MOD(A B)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION MOD(FUNCTION INTEGER(-7.5) 3)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
