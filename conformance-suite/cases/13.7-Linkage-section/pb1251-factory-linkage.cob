      *>--- conformance-case
      *> id: pb1251-factory-linkage
      *> rules: [2002-SR-13.6.2-1, 2014-SR-13.7.2-1, SR-13.7.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-definition-data-section-control
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR1: "The linkage section may be specified in a
      *> program definition, function definition, method definition,
      *> program prototype definition, or function prototype
      *> definition" (§2014:13.7.2 SR1 and §2002:13.6.2 SR1 likewise).
      *> The rule names every place the section has; a factory
      *> definition is none of them. The control has a working-storage
      *> section there. Fails if the program is accepted with no
      *> diagnostic at the marked section header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSLKF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM DSLKF.
       IDENTIFICATION DIVISION.
       CLASS-ID. DSLKFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
<<     LINKAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END FACTORY.
       END CLASS DSLKFK.
