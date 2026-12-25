      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-3-control
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021PK AS "1".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S021PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021LK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S021PK AS "1".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021LK.
