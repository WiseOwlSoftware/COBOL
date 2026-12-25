      *>--- conformance-case
      *> id: 2002-GR-11_7_3-2
      *> rules: [2002-GR-11.7.3-2, 2014-GR-11.8.3-2, 2002-GR-9.3.9-p2,
      *>    GR-11.8.4-2, GR-9.3.9-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:11.7.3 GR2 (OBJECT paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2 INHERITS I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "C1 GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2 INHERITS C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C2 GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS C2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C3 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "C3 GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS C3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           CLASS C2
           CLASS C3
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING R
           INVOKE R "GREET"
           INVOKE C2 "NEW" RETURNING R
           INVOKE R "GREET"
           INVOKE C3 "NEW" RETURNING R
           INVOKE R "GREET"
           STOP RUN.
       END PROGRAM MAINPROG.
