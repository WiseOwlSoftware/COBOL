      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-26
      *> rules: [2002-SR-12.2.6.2-26]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR26 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4).
       01 WS-LEN PIC 9.
       PROCEDURE DIVISION.
           MOVE "ABCDEFG" TO WS-CRT
           DISPLAY WS-CRT
           MOVE FUNCTION LENGTH(WS-CRT) TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
