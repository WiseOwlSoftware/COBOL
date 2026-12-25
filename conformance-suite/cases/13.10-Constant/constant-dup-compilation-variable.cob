      *>--- conformance-case
      *> id: constant-dup-compilation-variable
      *> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-dup-compilation-variable-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR9: duplicated constant-names shall have the same
      *> specification. These two name different compilation variables, both 5.
      *> Fails if the marked line is accepted in silence.
       >>DEFINE V1 AS 5
       >>DEFINE V2 AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDUPCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT FROM V1.
<<     01  K CONSTANT FROM V2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
