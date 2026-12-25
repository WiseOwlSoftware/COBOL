      *>--- conformance-case
      *> id: pb988-end-program-missing-precedes-control
      *> rules: [SR-10.7.3-1, 2014-SR-10.7.2-1, 2002-SR-10.6.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-program-missing-precedes: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988DK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FIRST".
           STOP RUN.
       END PROGRAM PB988DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988DSK.
       PROCEDURE DIVISION.
       SMAIN.
           DISPLAY "SECOND".
