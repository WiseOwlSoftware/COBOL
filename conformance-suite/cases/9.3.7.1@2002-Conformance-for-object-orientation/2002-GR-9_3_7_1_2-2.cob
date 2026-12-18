      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-2
      *> rules: [2002-GR-9.3.7.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR2 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       01 R PIC X(4).
       PROCEDURE DIVISION USING P RETURNING R.
       END METHOD SHOW.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       01 R PIC X(4).
       PROCEDURE DIVISION USING P RETURNING R.
       END METHOD SHOW.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       01 R PIC X(4).
       PROCEDURE DIVISION USING P RETURNING R.
           IF P = SELF
               MOVE "SAME" TO R
           ELSE
               MOVE "DIFF" TO R
           END-IF
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I1
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE I1.
       01 O2 USAGE OBJECT REFERENCE I2.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           INVOKE C "New" RETURNING O1
           SET O2 TO O1
           INVOKE O2 "SHOW" USING O1 RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINP.
