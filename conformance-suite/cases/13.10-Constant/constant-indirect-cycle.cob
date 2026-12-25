      *>--- conformance-case
      *> id: constant-indirect-cycle
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-indirect-cycle-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR5: no literal of the expression shall depend, directly
      *> or INDIRECTLY, on the value of constant-name-1: J depends on K, and K
      *> on J.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONINCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  J CONSTANT AS K + 1.
       01  K CONSTANT AS J + 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
