      *>--- conformance-case
      *> id: 2002-GR-9_3_10-p1
      *> rules: [2002-GR-9.3.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.10 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2 INHERITS FROM I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "M1 CALLED".
       END METHOD M1.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE I2.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING OREF
           INVOKE OREF "M1"
           STOP RUN.
       END PROGRAM MAINP.
