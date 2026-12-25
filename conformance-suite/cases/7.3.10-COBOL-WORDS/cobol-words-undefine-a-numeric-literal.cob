      *>--- conformance-case
      *> id: cobol-words-undefine-a-numeric-literal
      *> rules: [SR-7.3.10.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR2: "Each literal shall be an alphanumeric
      *> literal". The marked one is numeric.
      *> Fails if the marked line is accepted in silence.
<<     >>COBOL-WORDS UNDEFINE 5
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
