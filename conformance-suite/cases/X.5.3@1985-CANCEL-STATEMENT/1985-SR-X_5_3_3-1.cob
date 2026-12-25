      *>--- conformance-case
      *> id: 1985-SR-X_5_3_3-1
      *> rules: [1985-SR-X.5.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_3_3-1-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.3 SR1: literal-1 of CANCEL shall be a nonnumeric
      *> literal. It is numeric. The control cancels the program by
      *> name. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANNUM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CANNUMS".
<<         CANCEL 12.
           STOP RUN.
       END PROGRAM CANNUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANNUMS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CANNUMS.
