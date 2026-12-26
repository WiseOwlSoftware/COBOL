      *>--- conformance-case
      *> id: function_address_operand_not_located
      *> rules: [GR-8.4.3.12.4-4, 2014-GR-8.4.2.12.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR4 (§2014:8.4.2.12.3 GR4): "If the runtime
      *> system cannot locate the function, the EC-FUNCTION-NOT-FOUND
      *> exception condition is set to exist and the value of the
      *> address-identifier is the predefined address NULL." No
      *> function has the name NOSUCHFN. Without checking, a relation
      *> condition and a CALL argument read NULL. With checking, the
      *> declarative runs in each statement: the condition is not
      *> evaluated and the program is not called.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO FADDRA.
       01  WN PIC X(8) VALUE "NOSUCHFN".
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       NF-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           IF ADDRESS OF FUNCTION WN = NULL
               DISPLAY "NULL"
           END-IF
           CALL "FADDRN" USING BY CONTENT ADDRESS OF FUNCTION WN
           >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON
           IF ADDRESS OF FUNCTION WN = NULL
               DISPLAY "WRONG"
           END-IF
           DISPLAY "NEXT"
           CALL "FADDRN" USING BY CONTENT ADDRESS OF FUNCTION WN
           DISPLAY "LAST"
           >>TURN EC-FUNCTION-NOT-FOUND CHECKING OFF
           STOP RUN.
       END PROGRAM FADDRM.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0007" TO R
           GOBACK.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO FADDRA.
       PROCEDURE DIVISION USING L-FP.
           IF L-FP = NULL
               DISPLAY "CALLED WITH NULL"
           END-IF
           GOBACK.
       END PROGRAM FADDRN.
