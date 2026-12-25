      *>--- conformance-case
      *> id: function_that_is_not_found
      *> rules: [2014-GR-8.4.2.2.3-6, GR-8.4.3.2.4-6]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.3 GR6b: "If the function is not found, the
      *> EC-FUNCTION-NOT-FOUND exception condition is set to exist".
      *> The prototype NOWHERE gives the caller the signature, and no
      *> function of the run unit has that name. The declarative for the
      *> condition is executed and resumes after the MOVE statement,
      *> whose receiving item keeps its value.
       >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NOWHERE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION NOWHERE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNOTFND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NOWHERE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       D-P.
           DISPLAY "NOT FOUND"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE FUNCTION NOWHERE TO Y
           DISPLAY Y
           STOP RUN.
       END PROGRAM FNOTFND.
