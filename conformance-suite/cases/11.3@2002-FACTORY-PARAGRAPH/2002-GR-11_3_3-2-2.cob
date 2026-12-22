      *>--- conformance-case
      *> id: 2002-GR-11_3_3-2-2
      *> rules: [2002-GR-11.3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.3.3 GR2 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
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
       INTERFACE-ID. I2 INHERITS FROM I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I2.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-NAME.
       PROCEDURE DIVISION.
           DISPLAY "C3-FACTORY".
       END METHOD SHOW-NAME.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET-SELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I2.
       PROCEDURE DIVISION RETURNING OBJ.
           SET OBJ TO SELF.
       END METHOD GET-SELF.
       END FACTORY.
       END CLASS C3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C3
           INTERFACE I1
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       01 R2 USAGE OBJECT REFERENCE I2.
       PROCEDURE DIVISION.
           INVOKE C3 "GET-SELF" RETURNING R2
           SET R TO R2
           INVOKE R "SHOW-NAME"
           STOP RUN.
       END PROGRAM MAINP.
