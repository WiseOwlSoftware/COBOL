      *>--- conformance-case
      *> id: suite14_set_function_pointer_control
      *> rules: [2014-SR-14.9.35.2-20, SR-14.9.39.3-20]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of the suite14-set-function-pointer tests.
      *> §2014:14.9.35.2 SR20 (§2023:14.9.39.3 SR20) asks for a
      *> function-pointer on both sides, or NULL as the sender. F2
      *> takes the address in F1, and then NULL.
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
       PROGRAM-ID. WF9E3F9B.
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
           SET F2 TO F1
           IF F2 = F1 AND F2 NOT = NULL
               DISPLAY "ADDRESS"
           END-IF
           SET F2 TO NULL
           IF F2 = NULL
               DISPLAY "NULL"
           END-IF
           STOP RUN.
       END PROGRAM WF9E3F9B.
