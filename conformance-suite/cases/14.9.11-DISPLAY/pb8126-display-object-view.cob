      *>--- conformance-case
      *> id: pb8126-display-object-view
      *> rules: [SR-14.9.11.3-1, 2002-SR-14.8.10.2-1,
      *>    2014-SR-14.9.10.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8126. An object-view is an identifier of class
      *> object, which 2002 14.8.10.2 SR1, 2014 14.9.10.2 SR1 and
      *> 2023 14.9.11.3 SR1 exclude from identifier-1.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8126A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB8126A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8126M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB8126A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB8126A.
       01 Q USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN-1.
           INVOKE PB8126A "NEW" RETURNING O
           SET Q TO O
           SET O TO NULL
           DISPLAY "A" Q AS PB8126A
           STOP RUN.
