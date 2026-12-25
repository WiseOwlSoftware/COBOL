      *>--- conformance-case
      *> id: pb988-end-program-order-reversed-control
      *> rules: [SR-10.7.3-3, 2014-SR-10.7.2-1, 2014-SR-10.7.2-3,
      *>    2002-SR-10.6.2-3, 1985-SR-X.2.5.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-program-order-reversed:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988BK.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988BNK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988BNK.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
           EXIT PROGRAM.
       END PROGRAM PB988BNK.
       END PROGRAM PB988BK.
