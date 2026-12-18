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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           CALL "INNP"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       PROCEDURE DIVISION.
           DISPLAY WS-G
           EXIT PROGRAM.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       END PROGRAM OUTERP.
