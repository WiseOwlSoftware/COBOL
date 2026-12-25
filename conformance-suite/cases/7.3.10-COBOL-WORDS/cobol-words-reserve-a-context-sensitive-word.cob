      *>--- conformance-case
      *> id: cobol-words-reserve-a-context-sensitive-word
      *> rules: [SR-7.3.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR4: "The content of literal-2, literal-5, and
      *> literal-6 shall not be a reserved word, a context-sensitive
      *> word, nor an intrinsic function-name." YYYYMMDD is a
      *> context-sensitive word (§2023:8.10), of the ACCEPT statement.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
<<     >>COBOL-WORDS RESERVE "YYYYMMDD"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
