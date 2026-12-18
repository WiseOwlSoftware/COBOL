      *>--- conformance-case
      *> id: 2002-SR-13_16_17_2-3
      *> rules: [2002-SR-13.16.17.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.2 SR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTGLOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(3) IS GLOBAL VALUE 0.
       01 REC IS GLOBAL.
          05 F1 PIC 9(3) DESTINATION IS D1.
       PROCEDURE DIVISION.
           MOVE "123" TO REC
           CALL "INNER"
           DISPLAY D1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           VALIDATE REC
           DISPLAY "INNER " D1
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM DESTGLOB.
