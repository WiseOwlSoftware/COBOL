      *>--- conformance-case
      *> id: suite23_cobol_words_undefine_and_reserve
      *> rules: [SR-7.3.10.3-1, SR-7.3.10.3-2, SR-7.3.10.3-3,
      *>    SR-7.3.10.3-4, FMT-7.3.10.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR1 to SR4: the directives stand before the
      *> IDENTIFICATION DIVISION; REMOVAL is a reserved word, ZQX a word
      *> that is not reserved.
      *> The control of 7 flagged tests.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
