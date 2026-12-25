      *>--- conformance-case
      *> id: r85-library-text-not-in-reference-format
      *> rules: [1985-GR-XII.2.4-9]
      *> flag: {kind: syntax, at: [85], why: "the columns of the
      *>    library text show it"}
      *> control: r85-library-text-not-in-reference-format-control
      *> files: [R85LBAD.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "Library text must conform to the rules for
      *> COBOL reference format." Area A of the continuation line in
      *> the library text is not blank, and §1985:IV.7.2.2 says 'Area A
      *> of a continuation line must be blank'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZJF.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY R85LBAD.
           STOP RUN.
