      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3-2-control
      *> rules: [2014-SR-14.9.31.2-3, 2002-SR-14.8.31.2-3,
      *>    SR-14.9.33.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_9_31_2-3-2:
      *> the same source with a RESUME to M2, a procedure of the
      *> nondeclarative portion.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNBADC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT M2.
       H2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "Y" TO R.
       M2.
           DISPLAY "M2"
           GOBACK.
       END FUNCTION FNBADC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3FRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNBADC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FNBADC TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM SR3FRC.
