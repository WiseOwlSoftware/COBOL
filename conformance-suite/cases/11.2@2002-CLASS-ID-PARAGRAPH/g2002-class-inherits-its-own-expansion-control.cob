      *>--- conformance-case
      *> id: g2002-class-inherits-its-own-expansion-control
      *> rules: [2002-SR-11.2.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2002-class-inherits-its-own-expansion:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPITBK.
       END CLASS EXPITBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPCLBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS EXPITBK
           CLASS EXPCLBK.
       END CLASS EXPCLBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPMNBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM EXPMNBK.
