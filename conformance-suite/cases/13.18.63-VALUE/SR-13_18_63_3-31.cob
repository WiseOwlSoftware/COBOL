      *>--- conformance-case
      *> id: SR-13_18_63_3-31
      *> rules: [SR-13.18.63.3-31]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR31 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASCII-ALPHA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CHAR PIC X VALUE SPACE.
           88  UPPER-LETTER VALUE "A" THROUGH "Z" IN ASCII-ALPHA.
       PROCEDURE DIVISION.
           MOVE "M" TO WS-CHAR
           IF UPPER-LETTER
               DISPLAY "M IN RANGE"
           ELSE
               DISPLAY "M NOT IN RANGE"
           END-IF
           MOVE "5" TO WS-CHAR
           IF UPPER-LETTER
               DISPLAY "5 IN RANGE"
           ELSE
               DISPLAY "5 NOT IN RANGE"
           END-IF
           MOVE "A" TO WS-CHAR
           IF UPPER-LETTER
               DISPLAY "A IN RANGE"
           ELSE
               DISPLAY "A NOT IN RANGE"
           END-IF
           STOP RUN.
