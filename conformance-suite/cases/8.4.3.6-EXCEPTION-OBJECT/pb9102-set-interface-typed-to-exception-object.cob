      *>--- conformance-case
      *> id: pb9102-set-interface-typed-to-exception-object
      *> rules: [2002-SR-8.4.2.6.2-2, 2014-SR-8.4.2.6.2-2,
      *>    SR-8.4.3.6.3-2, 2002-SR-14.8.35.2-10,
      *>    2014-SR-14.9.35.2-10, SR-14.9.39.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9102. EXCEPTION-OBJECT is implicitly described as
      *> a universal object reference (§2014:8.4.2.6.2 SR2). A
      *> receiving operand described with an interface-name takes a
      *> reference described with an interface-name, a class-name or
      *> ACTIVE-CLASS, SELF or NULL (§2014:14.9.35.2 SR10), and a
      *> universal object reference is not in that list.
      *> EXCEPTION-OBJECT AS a class-name is the way to write it; its
      *> conformance is checked at run time.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB9102DI.
       END INTERFACE PB9102DI.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9102DC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB9102DC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9102D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB9102DI CLASS PB9102DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE OBJECT REFERENCE.
       01  T USAGE OBJECT REFERENCE PB9102DI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET U T TO EXCEPTION-OBJECT
           STOP RUN.
       END PROGRAM PB9102D.
