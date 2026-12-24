      *>--- conformance-case
      *> id: suite14-invoke-boolean-literal
      *> rules: [2002-SR-14.8.22.2-2, 2014-SR-14.9.22.2-2,
      *>    SR-14.9.23.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_invoke_literal_class_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR2: "Literal-1 shall be of class alphanumeric
      *> or national" The marked literal is of class boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W33B40B0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE BASE.
       01  O2 USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BASE "NEW" RETURNING O1
<<         INVOKE BASE B"101" RETURNING O2
           IF O1 NOT = NULL AND O2 NOT = NULL AND O1 NOT = O2
               DISPLAY "TWO OBJECTS"
           END-IF
           STOP RUN.
