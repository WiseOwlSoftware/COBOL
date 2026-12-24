      *>--- conformance-case
      *> id: suite23-cobol-words-inside-the-program
      *> rules: [SR-7.3.10.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR1: "The COBOL-WORDS directive may be specified
      *> only before the first IDENTIFICATION DIVISION within a
      *> compilation group." The marked one stands after it.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
       IDENTIFICATION DIVISION.
<<     >>COBOL-WORDS RESERVE "ZQX"
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
