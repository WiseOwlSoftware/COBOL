      *>--- conformance-case
      *> id: 2002-GR-11_3_3-2
      *> rules: [2002-GR-11.3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.3.3 GR2 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR2
      *> c) the class containing the factory object inherits a class
      *> whose factory object implements int-1. The test types SELF as
      *> I1 only in C1, where a) already applies; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-NAME.
       PROCEDURE DIVISION.
       END METHOD SHOW-NAME.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-NAME.
       PROCEDURE DIVISION.
           DISPLAY "C1-FACTORY".
       END METHOD SHOW-NAME.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET-SELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING OBJ.
           SET OBJ TO SELF.
       END METHOD GET-SELF.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2 INHERITS C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-NAME OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C2-FACTORY".
       END METHOD SHOW-NAME.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET-ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING OBJ.
           SET OBJ TO SELF.
       END METHOD GET-ME.
       END FACTORY.
       END CLASS C2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           CLASS C2
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           INVOKE C1 "GET-SELF" RETURNING R
           INVOKE R "SHOW-NAME"
           INVOKE C2 "GET-ME" RETURNING R
           INVOKE R "SHOW-NAME"
           STOP RUN.
       END PROGRAM MAINP.
