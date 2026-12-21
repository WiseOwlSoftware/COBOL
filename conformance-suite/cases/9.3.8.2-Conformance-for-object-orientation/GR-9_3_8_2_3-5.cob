      *>--- conformance-case
      *> id: GR-9_3_8_2_3-5
      *> rules: [GR-9.3.8.2.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.8.2.3 GR5 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS C
           INTERFACE I2.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUTN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION USING V.
           MOVE V TO N.
       END METHOD PUTN.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "N=" N.
       END METHOD SAY.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C.
       01 Y USAGE OBJECT REFERENCE C.
       01 X USAGE OBJECT REFERENCE I2.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING O.
           INVOKE O "PUTN" USING W.
           INVOKE O "GETV" RETURNING Y.
           INVOKE Y "SAY".
           SET X TO O.
           INVOKE X "GETV" RETURNING U.
           INVOKE U "SAY".
           IF U = O
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF.
           STOP RUN.
       END PROGRAM MAINP.
