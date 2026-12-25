      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-3
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_3_7_2-2-3-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 - "shall be alphanumeric literals or
      *> national literals": B"1" is a boolean literal. The program it
      *> would name is defined above, so the literal is all that is
      *> wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021P AS "1".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S021P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM S021P AS B"1".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L.
