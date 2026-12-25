      *>--- conformance-case
      *> id: constant-length-indirect-cycle
      *> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-length-indirect-cycle-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR4: the length of data-name-2 shall not depend, directly
      *> or INDIRECTLY, on the value of constant-name-1: W takes its length from
      *> J, whose value is taken from K.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONLICY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS LENGTH OF W.
<<     01  J CONSTANT AS K + 1.
       01  W PIC X(J).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
