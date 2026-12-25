      *>--- conformance-case
      *> id: constant-byte-length-cycle
      *> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-byte-length-cycle-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR4: the length of data-name-1 shall not depend on the
      *> value of constant-name-1 (the BYTE-LENGTH OF form).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT AS BYTE-LENGTH OF W.
       01  W PIC X(K).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
