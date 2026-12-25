      *>--- conformance-case
      *> id: cobol-words-substitute-a-user-word
      *> rules: [SR-7.3.10.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: cobol_words_equate_and_substitute_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR3: "The content of literal-1, literal-3, and
      *> literal-4 shall be a reserved word, a context-sensitive word,
      *> or an intrinsic function name." Literal-4 is QWX, which is
      *> none.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS EQUATE "REMOVAL" WITH "ZQX"
<<     >>COBOL-WORDS SUBSTITUTE "QWX" BY "ZQY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWES.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
