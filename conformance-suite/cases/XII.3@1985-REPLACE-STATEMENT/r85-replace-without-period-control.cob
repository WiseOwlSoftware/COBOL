      *>--- conformance-case
      *> id: r85-replace-without-period-control
      *> rules: [1985-SR-XII.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR2: "A REPLACE statement must be terminated by
      *> a separator period." The program without the violation; the
      *> control of r85-replace-without-period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZLC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==XX== BY ==YY==. DISPLAY "DONE".
           STOP RUN.
