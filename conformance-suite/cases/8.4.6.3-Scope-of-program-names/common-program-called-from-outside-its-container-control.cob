      *>--- conformance-case
      *> id: common-program-called-from-outside-its-container-control
      *> rules: [2002-SR-8.4.5.2-2, 2014-SR-8.4.5.2-2, SR-8.4.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> common-program-called-from-outside-its-container: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "MIDP" AS NESTED.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "COMMP" AS NESTED.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMP IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM COMMP.
       END PROGRAM MIDP.
       END PROGRAM OUTP-C.
