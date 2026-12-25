      *>--- conformance-case
      *> id: g2002-repository-two-program-specifiers
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-two-program-specifiers-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the first specifier of RPPONE has no
      *> literal and the second has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPONE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPPONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPTWO AS "RPPTWO".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPPTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM RPPONE
<<         PROGRAM RPPONE AS "RPPTWO".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPPMN.
