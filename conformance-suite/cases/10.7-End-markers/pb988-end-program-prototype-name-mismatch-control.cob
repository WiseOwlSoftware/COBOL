      *>--- conformance-case
      *> id: pb988-end-program-prototype-name-mismatch-control
      *> rules: [SR-10.7.3-8, 2014-SR-10.7.2-8, 2002-SR-10.6.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-program-prototype-name-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988PK IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PB988PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988PMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB988PMK.
