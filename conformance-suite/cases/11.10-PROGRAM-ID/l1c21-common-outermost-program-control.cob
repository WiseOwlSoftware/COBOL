      *>--- conformance-case
      *> id: l1c21-common-outermost-program-control
      *> rules: [SR-11.10.3-4, 2014-SR-11.10.2-4, 2002-SR-11.9.2-4,
      *>    1985-SR-X.3.1.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of l1c21-common-outermost-program:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21JK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21KK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21KK IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "K"
           EXIT PROGRAM.
       END PROGRAM L1C21KK.
       END PROGRAM L1C21JK.
