      *>--- conformance-case
      *> id: SR-11_10_3-1
      *> rules: [SR-11.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.10.3 SR1 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIDLIT AS "PIDLITX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(12) VALUE "PROGRAM-ID".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY "AS LITERAL OK"
           STOP RUN.
       END PROGRAM PIDLIT.
