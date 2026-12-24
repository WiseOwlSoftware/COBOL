      *>--- conformance-case
      *> id: 2002-SR-13_16_17_2-3
      *> rules: [2002-SR-13.16.17.2-3, 2014-SR-13.18.18.2-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.2 SR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 2002
      *> VALUE rules: a numeric-edited item's VALUE literal shall be
      *> alphanumeric. 'E1 PIC ZZ9 VALUE 0' uses a numeric literal,
      *> which only a later edition allows; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTGLOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(3) IS GLOBAL VALUE 0.
       01 E1 PIC ZZ9 IS GLOBAL.
       01 REC IS GLOBAL.
          05 F1 PIC 9(3) DESTINATION IS D1.
       PROCEDURE DIVISION.
           MOVE 123 TO F1
           CALL "INNER"
           MOVE D1 TO E1
           DISPLAY E1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           VALIDATE REC
           MOVE D1 TO E1
           DISPLAY "INNER " E1
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM DESTGLOB.
