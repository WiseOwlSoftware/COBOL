      *>--- conformance-case
      *> id: suite14-initialize-replacing-function-literal
      *> rules: [2014-SR-14.9.19.2-2, SR-14.9.20.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_initialize_replacing_function_pointer_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.19.2 SR2: "For each DATA-POINTER, FUNCTION-POINTER,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER phrase specified as the
      *> category-name in the REPLACING phrase, identifier-2 shall be
      *> specified."
      *> The marked FUNCTION-POINTER phrase has a literal.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W14INIF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "F" TO RES
           GOBACK.
       END FUNCTION W14INIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W77EC20A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W14INIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FUNCTION-POINTER TO W14INIF.
       01  F2 USAGE FUNCTION-POINTER TO W14INIF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET F2 TO ADDRESS OF FUNCTION W14INIF
<<         INITIALIZE F1 REPLACING FUNCTION-POINTER DATA BY "A"
           IF F1 = F2 AND F1 NOT = NULL
               DISPLAY "FUNCTION-POINTER"
           END-IF
           STOP RUN.
       END PROGRAM W77EC20A.
