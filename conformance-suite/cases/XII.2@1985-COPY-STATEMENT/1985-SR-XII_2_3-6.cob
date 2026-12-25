      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-6
      *> rules: [1985-SR-XII.2.3-6, 2002-SR-7.1.2.2-10,
      *>    2014-SR-7.2.2.2-10, 2014-GR-7.2.1.2-p2]
      *> flag: {kind: syntax, at: [85, 2002, 2014], why: "the word
      *>    stands in the statement"}
      *> control: 1985-SR-XII_2_3-6-control
      *> files: [PB5085LB.cpy, BY.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR6: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY'." Word-1 is COPY. The library holds a text
      *> named BY, so no compiler refuses the line only because it
      *> looks for that text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZDF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PB5085LB REPLACING COPY BY DISPLAY.
           STOP RUN.
