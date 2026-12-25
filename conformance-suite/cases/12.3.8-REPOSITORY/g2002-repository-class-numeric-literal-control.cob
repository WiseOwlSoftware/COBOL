      *>--- conformance-case
      *> id: g2002-repository-class-numeric-literal-control
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-class-numeric-literal:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. RLCUBK AS "12".
       END CLASS RLCUBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLCMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RLCUBK AS "12".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLCMNBK.
