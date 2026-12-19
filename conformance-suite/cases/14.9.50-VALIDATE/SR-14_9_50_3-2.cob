      *>--- conformance-case
      *> id: SR-14_9_50_3-2
      *> rules: [SR-14.9.50.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.50.3 SR2 (VALIDATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F1 PIC X(3) VALUE "ABC".
          05 F2 PIC 9(2) VALUE 42.
       01  F2-E PIC Z9.
       PROCEDURE DIVISION.
           VALIDATE REC
           DISPLAY F1
           MOVE F2 TO F2-E
           DISPLAY F2-E
           STOP RUN.
