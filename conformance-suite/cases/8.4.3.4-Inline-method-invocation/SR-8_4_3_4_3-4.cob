      *>--- conformance-case
      *> id: SR-8_4_3_4_3-4
      *> rules: [SR-8.4.3.4.3-4, 2014-SR-8.4.2.4.2-3,
      *>    2014-SR-8.4.2.4.2-4, 2014-GR-8.4.2.4.3-1, GR-8.4.3.4.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.4.3 SR4 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ANSWER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RESULT PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-RESULT.
           MOVE 1234 TO LS-RESULT
           GOBACK.
       END METHOD ANSWER.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4).
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE CALC :: "ANSWER" TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = CALC :: "ANSWER" + 1
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
