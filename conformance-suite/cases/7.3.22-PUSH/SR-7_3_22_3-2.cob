      *>--- conformance-case
      *> id: SR-7_3_22_3-2
      *> rules: [SR-7.3.22.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.22.3 SR2 (PUSH directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PUSHDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01  WS-A-E PIC X.
       PROCEDURE DIVISION.
       >>PUSH CALL-CONVENTION
       >>CALL-CONVENTION COBOL
           DISPLAY "PUSHED"
       >>POP CALL-CONVENTION
           ADD 1 TO WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY "A=" WS-A-E
           STOP RUN.
