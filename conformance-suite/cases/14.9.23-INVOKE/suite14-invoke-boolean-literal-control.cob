      *>--- conformance-case
      *> id: suite14-invoke-boolean-literal-control
      *> rules: [2002-SR-14.8.22.2-2, 2014-SR-14.9.22.2-2,
      *>    SR-14.9.23.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> suite14-invoke-boolean-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W33B40B0-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE BASE.
       01  U1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BASE "NEW" RETURNING O1
           SET U1 TO O1
           IF U1 = NULL
               INVOKE U1 "NEW"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
