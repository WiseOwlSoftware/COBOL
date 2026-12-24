      *>--- conformance-case
      *> id: copy-partial-word-2-of-two-text-words
      *> rules: [SR-7.2.3.3-12, 2014-SR-7.2.2.2-14, 2002-SR-7.1.2.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_two_statements_partial_word
      *> files: [CPWHOLE.cpy, CPWORD.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR12: "Partial-word-2 shall consist of zero or
      *> one text-word." On the marked line it is two.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY CPWHOLE REPLACING LEADING ==QA== BY ==BB CC==.
       01 OWN PIC X.
       COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           DISPLAY CC-X
           STOP RUN.
