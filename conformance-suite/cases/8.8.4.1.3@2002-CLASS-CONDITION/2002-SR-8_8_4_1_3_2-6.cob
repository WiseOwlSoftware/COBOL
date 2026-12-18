      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_3_2-6
      *> rules: [2002-SR-8.8.4.1.3.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.2 SR6 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           IF WS-TEXT IS STD-ALPHA
               DISPLAY "IN ALPHABET"
           ELSE
               DISPLAY "NOT IN ALPHABET"
           END-IF
           STOP RUN.
