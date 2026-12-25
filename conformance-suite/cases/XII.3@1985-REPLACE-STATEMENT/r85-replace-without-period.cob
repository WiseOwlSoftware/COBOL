      *>--- conformance-case
      *> id: r85-replace-without-period
      *> rules: [1985-SR-XII.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-replace-without-period-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR2: "A REPLACE statement must be terminated by
      *> a separator period." No separator period follows
      *> pseudo-text-2; the period of the line ends the DISPLAY
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZLF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==XX== BY ==YY== DISPLAY "DONE".
           STOP RUN.
