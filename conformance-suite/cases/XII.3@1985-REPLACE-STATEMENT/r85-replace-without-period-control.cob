      *>--- conformance-case
      *> id: r85-replace-without-period-control
      *> rules: [1985-SR-XII.3.3-2, 2002-FMT-7.1.3.1,
      *>    2014-FMT-7.2.3.1, FMT-7.2.4.2]
      *> accept: {from: 85}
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
