      *>--- conformance-case
      *> id: SR-14_9_13_3-3
      *> rules: [SR-14.9.13.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.3 SR3 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CHAR PIC X VALUE 'A'.
       PROCEDURE DIVISION.
           EVALUATE WS-CHAR
             WHEN '0' THRU 'Z' IN ASC-SEQ
               DISPLAY 'A IN RANGE'
             WHEN OTHER
               DISPLAY 'A NOT IN RANGE'
           END-EVALUATE
           MOVE 'a' TO WS-CHAR
           EVALUATE WS-CHAR
             WHEN '0' THRU 'Z' IN ASC-SEQ
               DISPLAY 'LOWER A IN RANGE'
             WHEN OTHER
               DISPLAY 'LOWER A NOT IN RANGE'
           END-EVALUATE
           STOP RUN.
