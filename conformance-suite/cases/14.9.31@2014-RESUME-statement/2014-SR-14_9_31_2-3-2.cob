      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3-2
      *> rules: [2014-SR-14.9.31.2-3, 2002-SR-14.8.31.2-3,
      *>    SR-14.9.33.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_31_2-3-2-control
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.31.2 SR3 (§2002:14.8.31.2 SR3, §2023:14.9.33.3 SR3):
      *> procedure-name-1 of a RESUME statement is a procedure of the
      *> nondeclarative portion of the same function, method, or
      *> program.
      *> H2 is a procedure of the declaratives of this function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNBAD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
<<         RESUME AT H2.
       H2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "Y" TO R.
       M2.
           DISPLAY "M2"
           GOBACK.
       END FUNCTION FNBAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3FR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FNBAD TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM SR3FR.
