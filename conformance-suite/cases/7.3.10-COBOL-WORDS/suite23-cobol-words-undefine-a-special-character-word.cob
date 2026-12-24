      *>--- conformance-case
      *> id: suite23-cobol-words-undefine-a-special-character-word
      *> rules: [SR-7.3.10.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR3: "The content of these literals shall not be
      *> a special-character word."
      *> Fails if the marked line is accepted in silence.
<<     >>COBOL-WORDS UNDEFINE "+"
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
