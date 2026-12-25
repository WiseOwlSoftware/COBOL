      *>--- conformance-case
      *> id: g2002-repository-interface-numeric-literal-control
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-interface-numeric-literal:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RLIUBK AS "12".
       END INTERFACE RLIUBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLIMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE RLIUBK AS "12".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLIMNBK.
