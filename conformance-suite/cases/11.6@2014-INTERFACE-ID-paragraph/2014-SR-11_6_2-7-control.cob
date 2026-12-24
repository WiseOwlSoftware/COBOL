      *>--- conformance-case
      *> id: 2014-SR-11_6_2-7-control
      *> rules: [2014-SR-11.6.2-7, 2014-SR-11.3.2-9, SR-11.3.3-9,
      *>    SR-11.6.3-7]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_6_2-7:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1627K USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE I1627K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1627MK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1627MK.
