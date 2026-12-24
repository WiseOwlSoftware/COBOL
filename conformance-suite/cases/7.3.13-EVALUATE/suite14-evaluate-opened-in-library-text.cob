      *>--- conformance-case
      *> id: suite14-evaluate-opened-in-library-text
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9, 2002-SR-7.2.10.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_evaluate_all_in_library_text
      *> files: [W14EVB.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.3.10.2 SR9: "The phrases of a given EVALUATE directive
      *> shall be specified all in the same library text or all in
      *> source-text."
      *> The EVALUATE directive begins in library text and its
      *> END-EVALUATE phrase is in the source text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9FZXS7.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14EVB.
<<     >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
