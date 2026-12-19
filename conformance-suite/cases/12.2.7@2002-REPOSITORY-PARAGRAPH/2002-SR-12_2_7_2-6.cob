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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR6 b): 'there shall be information in the
      *> external repository for the class class-name-1'; also DISPLAY
      *> of unedited numeric WS-N breaks the portability rules; what the
      *> text leaves to the implementor, which this test does not show:
      *> GR6: 'It is implementor-defined how the information in the
      *> class specifier and the external repository are used to
      *> determine which class is used.' Whether Counter, defined
      *> earlier in the group, is in the repository is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-128); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Answer AS "Answer".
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
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "Answer" RETURNING WS-N
           MOVE WS-N TO WS-E
           DISPLAY "ANSWER " WS-E
           STOP RUN.
       END PROGRAM REPOTEST.
