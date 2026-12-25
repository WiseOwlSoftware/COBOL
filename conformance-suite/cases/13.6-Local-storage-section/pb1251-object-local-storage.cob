      *>--- conformance-case
      *> id: pb1251-object-local-storage
      *> rules: [2002-SR-13.5.2-1, 2014-SR-13.6.2-1, SR-13.6.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-definition-data-section-control
      *> source-format: fixed
      *>---
      *> §2023:13.6.3 SR1: "The local-storage section may be specified
      *> in a program definition or function definition or in a method
      *> definition contained in a class definition" (§2014:13.6.2 SR1
      *> and §2002:13.5.2 SR1 likewise). The rule names every place the
      *> section has; an instance definition is none of them. The
      *> control has a working-storage section there. Fails if the
      *> program is accepted with no diagnostic at the marked section
      *> header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSLSO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM DSLSO.
       IDENTIFICATION DIVISION.
       CLASS-ID. DSLSOK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
<<     LOCAL-STORAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END OBJECT.
       END CLASS DSLSOK.
