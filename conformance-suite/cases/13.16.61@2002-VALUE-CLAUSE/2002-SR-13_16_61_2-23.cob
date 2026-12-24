      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-23
      *> rules: [2002-SR-13.16.61.2-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR23 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CH PIC X VALUE "C".
          88 IN-REV-RANGE VALUE "C" THRU "A" IN ALPHA-REV.
       PROCEDURE DIVISION.
           MOVE "B" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "B YES"
           ELSE
              DISPLAY "B NO"
           END-IF
           MOVE "A" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "A YES"
           ELSE
              DISPLAY "A NO"
           END-IF
           MOVE "D" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "D YES"
           ELSE
              DISPLAY "D NO"
           END-IF
           STOP RUN.
