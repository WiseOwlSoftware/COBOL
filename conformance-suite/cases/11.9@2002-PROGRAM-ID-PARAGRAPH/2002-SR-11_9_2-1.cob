      *>--- conformance-case
      *> id: 2002-SR-11_9_2-1
      *> rules: [2002-SR-11.9.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.9.2 SR1 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASTEST AS "ASTEST".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(13) VALUE "AS LITERAL OK".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           STOP RUN.
