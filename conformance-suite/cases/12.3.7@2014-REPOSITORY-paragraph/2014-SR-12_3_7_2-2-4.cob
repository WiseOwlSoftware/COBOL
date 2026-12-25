      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-4
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_3_7_2-2-4-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 - "shall be neither figurative constants nor
      *> zero-length literals": ALL "Z" is a figurative constant. The
      *> program it would name is defined above, so the literal is all
      *> that is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021P AS "Z".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S021P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM S021P AS ALL "Z".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L1.
