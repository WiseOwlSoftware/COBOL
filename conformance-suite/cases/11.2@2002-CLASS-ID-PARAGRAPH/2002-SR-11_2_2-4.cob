      *>--- conformance-case
      *> id: 2002-SR-11_2_2-4
      *> rules: [2002-SR-11.2.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR4 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ROOTCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "ROOT GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS ROOTCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. DERIVCLS INHERITS FROM ROOTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ROOTCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "DERIVED HELLO".
       END METHOD HELLO.
       END OBJECT.
       END CLASS DERIVCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DERIVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE DERIVCLS.
       PROCEDURE DIVISION.
           INVOKE DERIVCLS "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           INVOKE OBJ "HELLO"
           STOP RUN.
       END PROGRAM MAINPRG.
