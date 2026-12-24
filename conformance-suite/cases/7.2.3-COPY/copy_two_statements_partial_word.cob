      *>--- conformance-case
      *> id: copy_two_statements_partial_word
      *> rules: [SR-7.2.3.3-1, 2014-SR-7.2.2.2-1, 2002-SR-7.1.2.2-1,
      *>    SR-7.2.3.3-2, 2014-SR-7.2.2.2-2, 2002-SR-7.1.2.2-2,
      *>    SR-7.2.3.3-11, 2014-SR-7.2.2.2-13, 2002-SR-7.1.2.2-14,
      *>    SR-7.2.3.3-12, 2014-SR-7.2.2.2-14, 2002-SR-7.1.2.2-15]
      *> accept: {from: 2002}
      *> files: [CPWHOLE.cpy, CPWORD.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR1, SR2, SR11 and SR12 (the same rules in 2014
      *> and 2002): a space precedes each COPY statement, none stands
      *> within another, and each partial word is one text-word.
      *> The control of 4 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPWHOLE REPLACING LEADING ==AA== BY ==BB==.
       01 OWN PIC X.
       COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY BB-X
           DISPLAY CC-X
           STOP RUN.
