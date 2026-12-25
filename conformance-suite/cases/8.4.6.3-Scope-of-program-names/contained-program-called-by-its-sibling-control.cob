      *>--- conformance-case
      *> id: contained-program-called-by-its-sibling-control
      *> rules: [2002-SR-8.4.5.2-1, 2014-SR-8.4.5.2-1, SR-8.4.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of contained-program-called-by-its-sibling: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTS-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SIBA" AS NESTED.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SIBB" AS NESTED.
           GOBACK.
       END PROGRAM SIBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBB IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM SIBB.
       END PROGRAM OUTS-C.
