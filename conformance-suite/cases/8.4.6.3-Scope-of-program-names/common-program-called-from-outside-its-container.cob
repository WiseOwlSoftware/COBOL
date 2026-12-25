      *>--- conformance-case
      *> id: common-program-called-from-outside-its-container
      *> rules: [2002-SR-8.4.5.2-2, 2014-SR-8.4.5.2-2, SR-8.4.6.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: common-program-called-from-outside-its-container-control
      *>---
      *> §2023:8.4.6.3 SR2: the name of a common program "may be
      *> referenced only by statements included in that containing
      *> program and any programs directly or indirectly contained
      *> within that containing program". COMMP is directly contained in
      *> MIDP, and the marked line stands in the program that contains
      *> MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         CALL "COMMP" AS NESTED.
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
       END PROGRAM OUTP.
