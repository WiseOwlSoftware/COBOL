      *>--- conformance-case
      *> id: GR-9_3_8_2_3-4
      *> rules: [GR-9.3.8.2.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR4 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CLSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSB INHERITS CLSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CLSB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSA
           CLASS CLSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CLSA.
       01 V PIC 9.
       01  V-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CLSB "NEW" RETURNING OBJ
           INVOKE OBJ "GETVAL" RETURNING V
           MOVE V TO V-E
           DISPLAY "V=" V-E
           STOP RUN.
       END PROGRAM MAINP.
