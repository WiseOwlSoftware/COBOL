      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-5-control
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-2-5:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021PK AS "12".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S021PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L2K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S021PK AS "12".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L2K.
