      *>--- conformance-case
      *> id: g2002-repository-two-program-specifiers-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-two-program-specifiers:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPONEK.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPPONEK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPTWOK AS "RPPTWOK".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPPTWOK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM RPPONEK
           PROGRAM RPPONEK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPPMNK.
