      *>--- conformance-case
      *> id: g2002-repository-interface-numeric-literal
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-interface-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR2 - "shall be alphanumeric literals or
      *> national literals": 12, literal-2 of the INTERFACE phrase, is a
      *> numeric literal. The unit it would name is defined above, so
      *> the literal is all that is wrong.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RLIUB AS "12".
       END INTERFACE RLIUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLIMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         INTERFACE RLIUB AS 12.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLIMNB.
