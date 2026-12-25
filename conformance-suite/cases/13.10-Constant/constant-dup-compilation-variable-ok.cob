      *>--- conformance-case
      *> id: constant-dup-compilation-variable-ok
      *> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-dup-compilation-variable:
      *> the same program with the violation removed.
       >>DEFINE V1 AS 5
       >>DEFINE V2 AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDUPCV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT FROM V1.
       01  K CONSTANT FROM V1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
