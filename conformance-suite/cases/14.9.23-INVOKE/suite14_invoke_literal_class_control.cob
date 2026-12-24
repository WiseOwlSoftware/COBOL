      *>--- conformance-case
      *> id: suite14_invoke_literal_class_control
      *> rules: [2002-SR-14.8.22.2-2, 2014-SR-14.9.22.2-2,
      *>    SR-14.9.23.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-invoke-boolean-literal: §2014:14.9.22.2 SR2
      *> (§2002:14.8.22.2 SR2, §2023:14.9.23.3 SR2) allows a literal-1
      *> of class alphanumeric or national. Both name the method NEW,
      *> and each INVOKE returns an object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4F2125B.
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
           INVOKE BASE N"NEW" RETURNING O2
           IF O1 NOT = NULL AND O2 NOT = NULL AND O1 NOT = O2
               DISPLAY "TWO OBJECTS"
           END-IF
           STOP RUN.
