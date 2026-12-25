      *>--- conformance-case
      *> id: r85-copy-second-pseudo-text-1-comma
      *> rules: [1985-SR-XII.2.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-copy-second-pseudo-text-1-comma-control
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR9: "Pseudo-text-1 must not consist entirely
      *> of a separator comma or a separator semicolon." The
      *> pseudo-text-1 of the first pair complies, that of the second
      *> pair is a separator comma alone. Fails if a compiler checks
      *> only the first pair of the REPLACING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CPF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PDTEXT REPLACING ==QA== BY ==QB== ==, == BY ==QC==.
           STOP RUN.
