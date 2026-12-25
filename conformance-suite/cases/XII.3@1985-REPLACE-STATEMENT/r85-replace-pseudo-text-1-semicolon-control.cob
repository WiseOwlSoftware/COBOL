      *>--- conformance-case
      *> id: r85-replace-pseudo-text-1-semicolon-control
      *> rules: [1985-SR-XII.3.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR7: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." The program
      *> without the violation; the control of
      *> r85-replace-pseudo-text-1-semicolon.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZIC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZQ; ZZQ== BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
