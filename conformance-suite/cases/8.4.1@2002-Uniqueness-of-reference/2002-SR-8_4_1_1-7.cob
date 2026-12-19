      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-7
      *> rules: [2002-SR-8.4.1.1-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR7 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR7
      *> lets a name be unique when its spelling recurs in a containing
      *> or contained source element. The test has no duplicate name, so
      *> SR1 alone makes WS-G unique; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G PIC X(6) VALUE "GLOBAL" GLOBAL.
       PROCEDURE DIVISION.
           CALL "MIDP"
           DISPLAY "OUTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY WS-G
           CALL "INNP"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G PIC X(6) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY WS-G
           EXIT PROGRAM.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       END PROGRAM OUTERP.
