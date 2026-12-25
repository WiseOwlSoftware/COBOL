      *>--- conformance-case
      *> id: pb9102-set-class-typed-to-exception-object
      *> rules: [2002-SR-8.4.2.6.2-2, 2014-SR-8.4.2.6.2-2,
      *>    SR-8.4.3.6.3-2, 2002-SR-14.8.35.2-12,
      *>    2014-SR-14.9.35.2-12, SR-14.9.39.3-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb9102-set-class-typed-to-exception-object-control
      *>---
      *> kb/Work PB9102. EXCEPTION-OBJECT is implicitly described as
      *> a universal object reference (§2014:8.4.2.6.2 SR2). A
      *> receiving operand described with a class-name takes a
      *> reference described with a class-name or ACTIVE-CLASS, SELF
      *> or NULL (§2014:14.9.35.2 SR12), and a universal object
      *> reference is not in that list. EXCEPTION-OBJECT AS a
      *> class-name is the way to write it; its conformance is
      *> checked at run time. T is the second receiving operand and
      *> the first is legal: fails also if only the first is checked.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9102AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB9102AC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9102A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9102AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE OBJECT REFERENCE.
       01  T USAGE OBJECT REFERENCE PB9102AC.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET U T TO EXCEPTION-OBJECT
           STOP RUN.
       END PROGRAM PB9102A.
