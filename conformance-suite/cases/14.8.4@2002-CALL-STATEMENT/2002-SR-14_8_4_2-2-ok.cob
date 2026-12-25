      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-2-ok
      *> rules: [2002-SR-14.8.4.2-2, 2014-SR-14.9.4.2-2, SR-14.9.4.3-2,
      *>    1985-SR-X.5.2.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_4_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUBPROG-C".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "IN SUB".
           EXIT PROGRAM.
       END PROGRAM SUBPROG-C.
       END PROGRAM MAINPROG-C.
