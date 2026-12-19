      *>--- conformance-case
      *> id: SR-8_4_3_4_3-1
      *> rules: [SR-8.4.3.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.4.3 SR1 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetValue AS "GetValue".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 42 TO RES
           GOBACK.
       END METHOD GetValue.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3).
       PROCEDURE DIVISION.
           MOVE Counter :: "GetValue" TO WS-NUM
           DISPLAY WS-NUM
           COMPUTE WS-NUM = Counter :: "GetValue" + 1
           DISPLAY WS-NUM
           STOP RUN.
       END PROGRAM MAINPROG.
