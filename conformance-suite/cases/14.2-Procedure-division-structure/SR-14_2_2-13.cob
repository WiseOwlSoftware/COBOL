      *>--- conformance-case
      *> id: SR-14_2_2-13
      *> rules: [SR-14.2.2-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR13 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FHello AS "FHELLO".
       PROCEDURE DIVISION.
           DISPLAY "FACTORY HELLO".
       END METHOD FHello.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OHello AS "OHELLO".
       PROCEDURE DIVISION.
           DISPLAY "OBJECT HELLO".
       END METHOD OHello.
       END OBJECT.
       END CLASS Greeter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Greeter.
       PROCEDURE DIVISION.
           INVOKE Greeter "FHELLO"
           INVOKE Greeter "NEW" RETURNING obj
           INVOKE obj "OHELLO"
           STOP RUN.
       END PROGRAM MainProg.
