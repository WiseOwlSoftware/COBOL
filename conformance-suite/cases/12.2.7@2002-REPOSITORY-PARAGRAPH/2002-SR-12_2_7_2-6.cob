      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-6
      *> rules: [2002-SR-12.2.7.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR6 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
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
       METHOD-ID. Answer.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-N.
           MOVE 42 TO LS-N
           GOBACK.
       END METHOD Answer.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPOTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE Counter "Answer" RETURNING WS-N
           DISPLAY "ANSWER " WS-N
           STOP RUN.
       END PROGRAM REPOTEST.
