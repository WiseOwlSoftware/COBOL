      *>--- conformance-case
      *> id: copy-partial-word-1-of-two-text-words
      *> rules: [SR-7.2.3.3-11, 2014-SR-7.2.2.2-13, 2002-SR-7.1.2.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_two_statements_partial_word
      *> files: [CPWHOLE.cpy, CPWORD.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR11: "Partial-word-1 shall consist of one
      *> text-word." On the marked line it is two.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY CPWHOLE REPLACING LEADING ==QA QB== BY ==BB==.
       01 OWN PIC X.
       COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           DISPLAY CC-X
           STOP RUN.
