      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-6-control
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-2-6:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CK.
       END CLASS S021CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L3K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021CK AS "S021CK".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L3K.
