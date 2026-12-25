      *>--- conformance-case
      *> id: suite14_initialize_replacing_function_pointer_control
      *> rules: [2014-SR-14.9.19.2-2, SR-14.9.20.3-3,
      *>    2014-FMT-14.9.19.1, FMT-14.9.20.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of suite14-initialize-replacing-function-literal: the
      *> FUNCTION-POINTER phrase with identifier-2 (§2014:14.9.19.2
      *> SR2, §2023:14.9.20.3 SR3). F1 takes the address in F2.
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
       PROGRAM-ID. W6926F85.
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
           INITIALIZE F1 REPLACING FUNCTION-POINTER DATA BY F2
           IF F1 = F2 AND F1 NOT = NULL
               DISPLAY "FUNCTION-POINTER"
           END-IF
           STOP RUN.
       END PROGRAM W6926F85.
