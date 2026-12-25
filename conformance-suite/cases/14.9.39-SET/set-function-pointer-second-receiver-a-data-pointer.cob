      *>--- conformance-case
      *> id: set-function-pointer-second-receiver-a-data-pointer
      *> rules: [SR-14.9.39.3-20, 2014-SR-14.9.35.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_set_function_pointer_control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR20 (§2014:14.9.35.2 SR20): "Identifier-12
      *> shall reference a data item of category function-pointer." F2,
      *> the first receiver of the marked statement, is a
      *> function-pointer, and D1, the second one, a data-pointer.
      *> Fails if only the first receiver is checked.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W14SFP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "F" TO RES
           GOBACK.
       END FUNCTION W14SFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFP2D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W14SFP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FUNCTION-POINTER TO W14SFP.
       01  F2 USAGE FUNCTION-POINTER TO W14SFP.
       01  D1 USAGE POINTER.
       01  X1 PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
       MAIN-P.
           SET D1 TO ADDRESS OF X1
           SET F1 TO ADDRESS OF FUNCTION W14SFP
<<         SET F2 D1 TO F1
           IF F2 = F1 AND F2 NOT = NULL
               DISPLAY "ADDRESS"
           END-IF
           SET F2 TO NULL
           IF F2 = NULL
               DISPLAY "NULL"
           END-IF
           STOP RUN.
       END PROGRAM SETFP2D.
