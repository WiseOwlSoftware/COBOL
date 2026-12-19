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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs R, an unedited numeric item
      *> (PIC 99), and 14.9.11.4 GR1 leaves its displayed form to the
      *> implementor. The method's data division correctly omits a
      *> communication section; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LC-T PIC 99.
       LINKAGE SECTION.
       01 LS-IN PIC 99.
       01 LS-OUT PIC 99.
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
           MULTIPLY LS-IN BY 2 GIVING LC-T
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
       01 R PIC 99 VALUE 0.
       01 R-ED PIC Z9.
       PROCEDURE DIVISION.
           INVOKE CALC "TWICE" USING N RETURNING R
           MOVE R TO R-ED
           DISPLAY R-ED
           STOP RUN.
       END PROGRAM MAINPROG.
