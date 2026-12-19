      *>--- conformance-case
      *> id: 2002-GR-11_5_3-1
      *> rules: [2002-GR-11.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.5.3 GR1 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR1:
      *> literal-1, if specified, is the name of the interface that is
      *> externalized. SET S TO NULL / IF S = NULL prints the same line
      *> whatever external name the interface gets; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SHAPE AS "ExtShape".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DRAW.
       PROCEDURE DIVISION.
       END METHOD DRAW.
       END INTERFACE SHAPE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIRC INHERITS BASE IMPLEMENTS MYSHAPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE MYSHAPE AS "ExtShape".
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DRAW.
       PROCEDURE DIVISION.
           DISPLAY "CIRCLE DRAWN".
       END METHOD DRAW.
       END OBJECT.
       END CLASS CIRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CIRC
           INTERFACE MYSHAPE AS "ExtShape".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE MYSHAPE.
       PROCEDURE DIVISION.
           INVOKE CIRC "NEW" RETURNING S
           INVOKE S "DRAW"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM IFTEST.
