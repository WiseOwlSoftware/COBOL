      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-1
      *> rules: [1985-SR-X.5.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_2_3-1-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR1: literal-1 shall be a nonnumeric literal. It
      *> is numeric. The control calls the program by name. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALNUM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL 123.
           STOP RUN.
       END PROGRAM CALNUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALNUMS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALNUMS.
