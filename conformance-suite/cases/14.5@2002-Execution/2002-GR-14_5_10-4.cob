      *>--- conformance-case
      *> id: 2002-GR-14_5_10-4
      *> rules: [2002-GR-14.5.10-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any effect of destroying instance
      *> objects at run unit termination (a finalizer, or the state of a
      *> file closed by it) that a program could observe? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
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
           DISPLAY "HELLO FROM OBJECT"
           EXIT METHOD.
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           DISPLAY "BEFORE STOP RUN"
           STOP RUN.
       END PROGRAM MAINPGM.
