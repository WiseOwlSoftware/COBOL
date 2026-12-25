      *>--- conformance-case
      *> id: 2014-SR-11_6_2-2-control
      *> rules: [2002-SR-11.5.2-2, 2014-SR-11.6.2-2, SR-11.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_6_2-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. K1622K.
       END INTERFACE K1622K.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1622BK INHERITS FROM K1622K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE K1622K.
       END INTERFACE I1622BK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1622MK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1622MK.
