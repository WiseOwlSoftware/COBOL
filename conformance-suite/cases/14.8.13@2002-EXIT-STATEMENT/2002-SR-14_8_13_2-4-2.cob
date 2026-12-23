      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-4-2
      *> rules: [2002-SR-14.8.13.2-4, 2014-SR-14.9.13.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR4: "Identifier-1 is a sending operand." An
      *> object property as identifier-1 is therefore fetched through
      *> its GET method (no SET method exists here).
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
           EXIT PROGRAM RAISING ERRX OF H.
       END PROGRAM SUBP.
