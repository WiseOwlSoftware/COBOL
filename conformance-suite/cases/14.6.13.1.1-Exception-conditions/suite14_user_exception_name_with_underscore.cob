      *>--- conformance-case
      *> id: suite14_user_exception_name_with_underscore
      *> rules: [SR-14.6.13.1.1-p8, 2014-SR-14.6.12.1-p7,
      *>    2002-SR-14.5.12.1-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p7: "All user-defined exception conditions
      *> shall be nonfatal."
      *> A user-defined exception-name with an inner underscore is
      *> raised, runs its declarative and, being nonfatal, continues
      *> after RAISE.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WNH6O30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-USER-AB_C.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "D " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-AB_C
           DISPLAY "NEXT"
           STOP RUN.
