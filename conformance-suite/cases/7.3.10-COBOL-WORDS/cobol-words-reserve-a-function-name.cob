      *>--- conformance-case
      *> id: cobol-words-reserve-a-function-name
      *> rules: [SR-7.3.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR4: "The content of literal-2, literal-5, and
      *> literal-6 shall not be a reserved word, a context-sensitive
      *> word, nor an intrinsic function-name." ORD-MAX is the name of
      *> an intrinsic function (§2023:8.11), and neither a reserved nor
      *> a context-sensitive word.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
<<     >>COBOL-WORDS RESERVE "ORD-MAX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
