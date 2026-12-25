      *>--- conformance-case
      *> id: pb988-end-program-missing-container-control
      *> rules: [SR-10.7.3-1, 2014-SR-10.7.2-1, 2002-SR-10.6.2-1,
      *>    1985-GR-X.2.5.4-1, 1985-SR-X.2.3.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-program-missing-container: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988CK.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988CNK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988CNK.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
       END PROGRAM PB988CNK.
       END PROGRAM PB988CK.
