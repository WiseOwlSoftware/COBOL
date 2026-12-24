      *>--- conformance-case
      *> id: 2014-SR-11_3_2-9-control
      *> rules: [2014-SR-11.3.2-9, 2014-SR-11.6.2-7, SR-11.3.3-9,
      *>    SR-11.6.3-7]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_3_2-9:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G29GK INHERITS FROM BASE USING P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P.
       END CLASS G29GK.
