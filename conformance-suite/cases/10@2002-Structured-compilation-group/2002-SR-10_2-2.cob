      *>--- conformance-case
      *> id: 2002-SR-10_2-2
      *> rules: [2002-SR-10.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR2 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVDIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(10) VALUE "ENV OK".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM ENVDIV.
