      *>--- conformance-case
      *> id: suite23-cobol-words-undefine-a-user-word
      *> rules: [SR-7.3.10.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR3: "The content of literal-1, literal-3, and
      *> literal-4 shall be a reserved word, a context-sensitive word,
      *> or an intrinsic function name." QWX is none.
      *> Fails if the marked line is accepted in silence.
<<     >>COBOL-WORDS UNDEFINE "QWX"
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
