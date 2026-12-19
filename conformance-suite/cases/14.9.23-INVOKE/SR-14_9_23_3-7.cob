      *>--- conformance-case
      *> id: SR-14_9_23_3-7
      *> rules: [SR-14.9.23.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR7 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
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
       METHOD-ID. SAY-HI.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD SAY-HI.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY-BY.
       PROCEDURE DIVISION.
           DISPLAY "BYE".
       END METHOD SAY-BY.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 MNAME PIC X(6) VALUE "SAY-HI".
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING OBJ
           INVOKE OBJ MNAME
           MOVE "SAY-BY" TO MNAME
           INVOKE OBJ MNAME
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM INVTEST.
