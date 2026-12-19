      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-5
      *> rules: [2002-GR-9.3.7.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR5 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: GR5 a): universal returning item in interface-2 →
      *> interface-1 'is an object reference'; C's GETIT RETURNING
      *> OBJECT REFERENCE C conforms, so the program runs and shows 7
      *> and SAME; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETIT.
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
       01 V PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD GETIT.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION RETURNING X.
           MOVE V TO X
           GOBACK.
       END METHOD GETVAL.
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
       01 OI USAGE OBJECT REFERENCE I2.
       01 OU USAGE OBJECT REFERENCE.
       01 OC USAGE OBJECT REFERENCE C.
       01 N PIC 9 VALUE 0.
       01 NE PIC Z.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING OC
           SET OI TO OC
           INVOKE OI "GETIT" RETURNING OU
           INVOKE OU "GETVAL" RETURNING N
           MOVE N TO NE
           DISPLAY NE
           IF OU = OC
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
