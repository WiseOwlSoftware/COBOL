      *>--- conformance-case
      *> id: pb988-end-program-name-mismatch-control
      *> rules: [SR-10.7.3-2, 2014-SR-10.7.2-2, 2002-SR-10.6.2-2,
      *>    1985-SR-X.2.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-program-name-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988AK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM PB988AK.
