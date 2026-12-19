      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-2
      *> rules: [2002-SR-12.2.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR2 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR2: in a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'The CURSOR
      *> and CRT STATUS clauses in the SPECIAL-NAMES paragraph, the
      *> screen section... are dependent on the functionality of the
      *> processor.' Whether CRT STATUS is accepted at all is therefore
      *> left to the processor (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CLASS WITH EMPTY SPECIAL-NAMES IN INSTANCE DEFINITION
       IDENTIFICATION DIVISION.
       CLASS-ID. CRTCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWIT"
           EXIT METHOD.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CRTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CRTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CRTCLS.
       PROCEDURE DIVISION.
           INVOKE CRTCLS "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWIT"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
