      *>--- conformance-case
      *> id: 2014-SR-14_9_17_2-3
      *> rules: [2014-SR-14.9.17.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.17.2 SR3 (GOBACK statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC.
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS EXC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY ERRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-R USAGE OBJECT REFERENCE EXC.
       PROCEDURE DIVISION RETURNING LK-R.
           DISPLAY "GET-ERRX"
           INVOKE EXC "New" RETURNING LK-R.
       END METHOD.
       END OBJECT.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXC.
       EXC-PARA.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC
           CLASS HOLDER
           PROPERTY ERRX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE HOLDER.
       PROCEDURE DIVISION RAISING EXC.
           INVOKE HOLDER "New" RETURNING H
           DISPLAY "RAISING"
           GOBACK RAISING ERRX OF H.
       END PROGRAM SUBP.
