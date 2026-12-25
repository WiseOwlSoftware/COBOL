      *>--- conformance-case
      *> id: g2002-repository-two-interface-specifiers-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-two-interface-specifiers:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RPIONEK.
       END INTERFACE RPIONEK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RPITWOK AS "RPITWOK".
       END INTERFACE RPITWOK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPIMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE RPIONEK
           INTERFACE RPIONEK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPIMNK.
