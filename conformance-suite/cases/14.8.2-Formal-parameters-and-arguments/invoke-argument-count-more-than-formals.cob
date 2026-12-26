      *>--- conformance-case
      *> id: invoke-argument-count-more-than-formals
      *> rules: [SR-14.8.2.1-p1, 2014-SR-14.8.1-p1, 2002-SR-14.7.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-argument-count-more-than-formals-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): "The number of
      *> arguments in the activating element shall be equal to the number
      *> of formal parameters in the activated element". The marked
      *> INVOKE passes two arguments to a method that has one formal
      *> parameter. Fails if the numbers are compared for CALL only.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVMANYK.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
           DISPLAY X.
       END METHOD M1.
       END FACTORY.
       END CLASS INVMANYK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVMANY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVMANYK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
<<         INVOKE INVMANYK "M1" USING A A.
           STOP RUN.
       END PROGRAM INVMANY.
