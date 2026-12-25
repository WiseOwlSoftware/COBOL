      *>--- conformance-case
      *> id: r85-copy-pseudo-text-1-semicolon
      *> rules: [1985-SR-XII.2.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-copy-pseudo-text-1-semicolon-control
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR9: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." Pseudo-text-1 is
      *> a separator semicolon.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZGF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PDTEXT REPLACING ==; == BY ==NOWHERE==.
           STOP RUN.
