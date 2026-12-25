      *>--- conformance-case
      *> id: suite14-invoke-boolean-literal
      *> rules: [2002-SR-14.8.22.2-2, 2014-SR-14.9.22.2-2,
      *>    SR-14.9.23.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14-invoke-boolean-literal-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR2: "Literal-1 shall be of class alphanumeric
      *> or national" The marked literal is of class boolean. The object
      *> reference is universal, so no other rule names the method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W33B40B0.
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
<<             INVOKE U1 B"101"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
