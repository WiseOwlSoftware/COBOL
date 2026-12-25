      *>--- conformance-case
      *> id: 2014-SR-11_6_2-3-control
      *> rules: [2014-SR-11.6.2-3, 2002-SR-11.5.2-3, SR-11.6.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_6_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1623K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1623K.
       END INTERFACE I1623K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1623MK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1623MK.
