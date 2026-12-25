      *>--- conformance-case
      *> id: r85-copy-pseudo-text-1-semicolon-control
      *> rules: [1985-SR-XII.2.3-9]
      *> accept: [85]
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR9: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." The program
      *> without the violation; the control of
      *> r85-copy-pseudo-text-1-semicolon.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZGC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PDTEXT REPLACING ==ZZQ; ZZQ== BY ==NOWHERE==.
           STOP RUN.
