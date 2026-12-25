      *>--- conformance-case
      *> id: contained-program-called-by-its-sibling
      *> rules: [2002-SR-8.4.5.2-1, 2014-SR-8.4.5.2-1, SR-8.4.6.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: contained-program-called-by-its-sibling-control
      *>---
      *> §2023:8.4.6.3 SR1: the name of a program that does not possess
      *> the common attribute and is directly contained within another
      *> program "may be referenced only by statements included in that
      *> containing program or, if the program possesses the recursive
      *> attribute, in the program itself". SIBB is directly contained
      *> in OUTS, and the marked line stands in SIBA, another program
      *> that OUTS contains. In the control SIBB is a common program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SIBA" AS NESTED.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBA.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         CALL "SIBB" AS NESTED.
           GOBACK.
       END PROGRAM SIBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK.
       END PROGRAM SIBB.
       END PROGRAM OUTS.
