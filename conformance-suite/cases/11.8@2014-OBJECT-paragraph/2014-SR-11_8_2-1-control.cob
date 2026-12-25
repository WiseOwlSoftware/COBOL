      *>--- conformance-case
      *> id: 2014-SR-11_8_2-1-control
      *> rules: [2002-SR-11.7.2-1, 2014-SR-11.8.2-1, SR-11.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_8_2-1: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. K1821BK.
       END INTERFACE K1821BK.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE K1821BK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS K1821BK.
       END OBJECT.
       END CLASS K1821K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1821MK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1821MK.
