      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-2
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.2 SR2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> 14.7.1.2.2 governs arguments passed BY CONTENT/VALUE; the test
      *> passes O by the default BY REFERENCE, so 14.7.1.2.1 SR4b
      *> governs it, not this rule; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R PIC X(3).
       PROCEDURE DIVISION USING P RETURNING R.
           IF P = NULL
               MOVE "NUL" TO R
           ELSE
               MOVE "OBJ" TO R
           END-IF
           GOBACK.
       END METHOD CHK.
       END FACTORY.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C ONLY.
       01 R PIC X(3).
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING O
           INVOKE C "CHK" USING BY CONTENT O RETURNING R
           DISPLAY R
           SET O TO NULL
           INVOKE C "CHK" USING BY CONTENT O RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINPGM.
