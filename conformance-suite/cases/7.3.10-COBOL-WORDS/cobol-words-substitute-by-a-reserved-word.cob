      *>--- conformance-case
      *> id: cobol-words-substitute-by-a-reserved-word
      *> rules: [SR-7.3.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: cobol_words_equate_and_substitute_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR4: "The content of literal-2, literal-5, and
      *> literal-6 shall not be a reserved word, a context-sensitive
      *> word, nor an intrinsic function-name." Literal-5 is ADD, a
      *> reserved word.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS EQUATE "REMOVAL" WITH "ZQX"
<<     >>COBOL-WORDS SUBSTITUTE "REWIND" BY "ADD"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWES.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
