      *>--- conformance-case
      *> id: 2002-SR-10_5_2-4-legal
      *> rules: [2002-SR-10.5.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.5.2 SR4 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-K PIC 9 VALUE 2.
       LOCAL-STORAGE SECTION.
       01 LC-T PIC 99.
       LINKAGE SECTION.
       01 LS-IN PIC 99.
       01 LS-OUT PIC 99.
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
           MULTIPLY LS-IN BY WS-K GIVING LC-T
           MOVE LC-T TO LS-OUT.
       END METHOD TWICE.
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
       01 N PIC 99 VALUE 21.
       01 R PIC 99.
       PROCEDURE DIVISION.
           INVOKE CALC "TWICE" USING N RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINPROG.
