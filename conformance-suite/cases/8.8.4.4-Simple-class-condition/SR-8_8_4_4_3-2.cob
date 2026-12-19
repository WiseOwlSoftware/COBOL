      *>--- conformance-case
      *> id: SR-8_8_4_4_3-2
      *> rules: [SR-8.8.4.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR2 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC-ALPHA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           IF WS-TEXT IS ASC-ALPHA
               DISPLAY "IN ALPHABET"
           ELSE
               DISPLAY "NOT IN ALPHABET"
           END-IF
           IF WS-TEXT IS NOT ASC-ALPHA
               DISPLAY "NOT TEST TRUE"
           ELSE
               DISPLAY "NOT TEST FALSE"
           END-IF
           STOP RUN.
