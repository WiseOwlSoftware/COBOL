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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: I1 is not declared to inherit I2. SET O2 TO O1 and
      *> passing the I1-typed O1 BY REFERENCE to a universal P go beyond
      *> GR2's interface conformance, so a compiler may reject both; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       CLASS-ID. C INHERITS FROM BASE.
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
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O2 USAGE OBJECT REFERENCE I2.
       01 U USAGE OBJECT REFERENCE.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           INVOKE C "New" RETURNING O2
           SET U TO O2
           INVOKE O2 "SHOW" USING U RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINP.
