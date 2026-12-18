      *>--- conformance-case
      *> id: 2002-SR-13_16_30_2-3
      *> rules: [2002-SR-13.16.30.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.30.2 SR3 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(6) JUSTIFIED RIGHT.
       01  WS-B    PIC A(4) JUST RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "ABCDEF" TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
