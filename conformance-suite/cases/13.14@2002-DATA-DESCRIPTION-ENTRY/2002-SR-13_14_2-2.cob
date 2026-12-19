      *>--- conformance-case
      *> id: 2002-SR-13_14_2-2
      *> rules: [2002-SR-13.14.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR2 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-COUNT PIC 9(3) VALUE 5.
       77  WS-NAME PIC X(5) VALUE "HELLO".
       01  WS-COUNT-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 10 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           DISPLAY WS-NAME
           STOP RUN.
