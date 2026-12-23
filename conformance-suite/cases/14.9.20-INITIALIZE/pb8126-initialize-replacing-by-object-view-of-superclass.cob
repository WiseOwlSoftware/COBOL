      *>--- conformance-case
      *> id: pb8126-initialize-replacing-by-object-view-of-superclass
      *> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, 2002-SR-14.8.19.2-3,
      *>    2014-SR-14.9.19.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8126. The SET the rule asks (2002 14.8.19.2 SR3,
      *> 2014 14.9.19.2 SR3, 2023 14.9.20.3 SR4) is not valid here: Q
      *> AS BASE is of class BASE, which is not the class of O or a
      *> subclass of it.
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
           INITIALIZE O REPLACING OBJECT-REFERENCE DATA BY Q AS BASE
           STOP RUN.
