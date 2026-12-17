      *>--- conformance-case
      *> id: 2002-SR-13_14_2-9
      *> rules: [2002-SR-13.14.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR9 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-A "]"
           MOVE "ABCDEFGH" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "AB" TO WS-A
           DISPLAY "[" WS-A "]"
           STOP RUN.
