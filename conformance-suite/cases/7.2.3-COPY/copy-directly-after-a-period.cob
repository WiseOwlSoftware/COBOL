      *>--- conformance-case
      *> id: copy-directly-after-a-period
      *> rules: [SR-7.2.3.3-2, 2014-SR-7.2.2.2-2, 2002-SR-7.1.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_two_statements_partial_word
      *> files: [CPWHOLE.cpy, CPWORD.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR2: "A COPY statement shall be preceded by a
      *> space except when it is the first statement in a compilation
      *> group."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPWHOLE REPLACING LEADING ==AA== BY ==BB==.
<<     01 OWN PIC X.COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY BB-X
           DISPLAY "TEXT"
           STOP RUN.
