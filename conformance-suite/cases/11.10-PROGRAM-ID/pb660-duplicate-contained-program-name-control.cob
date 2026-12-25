      *>--- conformance-case
      *> id: pb660-duplicate-contained-program-name-control
      *> rules: [SR-8.4.6.3-p1, SR-11.10.3-3, 2014-SR-11.10.2-3,
      *>    1985-SR-X.3.1.3-2, 2002-SR-8.4.5.2-p1, 2014-SR-8.4.5.2-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3 p1: the names of the programs contained in one
      *> outermost program are unique, so the CALL invokes the first
      *> one. The control of pb660-duplicate-contained-program-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTM.
       PROCEDURE DIVISION.
       MAIN-M.
           CALL "PB660CTD".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTD.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY "C-FIRST".
           EXIT PROGRAM.
       END PROGRAM PB660CTD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTE.
       PROCEDURE DIVISION.
       MAIN-2.
           DISPLAY "C-SECOND".
           EXIT PROGRAM.
       END PROGRAM PB660CTE.
       END PROGRAM PB660CTM.
