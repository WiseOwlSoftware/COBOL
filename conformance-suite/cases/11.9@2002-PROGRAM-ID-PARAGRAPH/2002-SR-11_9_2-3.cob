      *>--- conformance-case
      *> id: 2002-SR-11_9_2-3
      *> rules: [2002-SR-11.9.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.9.2 SR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER1.
       PROCEDURE DIVISION.
           DISPLAY "OUTER1 START"
           CALL "SUBX"
           CALL "OUTER2"
           DISPLAY "OUTER1 END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       PROCEDURE DIVISION.
           DISPLAY "SUBX IN OUTER1"
           EXIT PROGRAM.
       END PROGRAM SUBX.
       END PROGRAM OUTER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER2.
       PROCEDURE DIVISION.
           CALL "SUBX"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       PROCEDURE DIVISION.
           DISPLAY "SUBX IN OUTER2"
           EXIT PROGRAM.
       END PROGRAM SUBX.
       END PROGRAM OUTER2.
