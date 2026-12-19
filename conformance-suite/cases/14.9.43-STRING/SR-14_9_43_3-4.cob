      *>--- conformance-case
      *> id: SR-14_9_43_3-4
      *> rules: [SR-14.9.43.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR4 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TARGET   PIC X(10) VALUE ALL "*".
       01  WS-PTR      PIC 99 VALUE 3.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED BY SIZE
                  "CD" DELIMITED BY SIZE
                  INTO WS-TARGET
                  WITH POINTER WS-PTR
           END-STRING
           DISPLAY WS-TARGET
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
