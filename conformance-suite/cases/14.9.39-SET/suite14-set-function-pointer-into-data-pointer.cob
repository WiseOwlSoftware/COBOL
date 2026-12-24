      *>--- conformance-case
      *> id: suite14-set-function-pointer-into-data-pointer
      *> rules: [2014-SR-14.9.35.2-20, SR-14.9.39.3-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_set_function_pointer_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR20: "Identifier-12 shall reference a data
      *> item of category function-pointer. Identifier-13 shall be of
      *> category function-pointer." The receiver D1 is a data-pointer.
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
       PROGRAM-ID. W56C774E.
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
<<         SET D1 TO F1
           IF F2 = F1 AND F2 NOT = NULL
               DISPLAY "ADDRESS"
           END-IF
           SET F2 TO NULL
           IF F2 = NULL
               DISPLAY "NULL"
           END-IF
           STOP RUN.
       END PROGRAM W56C774E.
