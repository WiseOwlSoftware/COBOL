      *>--- conformance-case
      *> id: cobol-words-one-word-in-two-options-and-cases
      *> rules: [SR-7.3.10.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: cobol_words_two_options_two_words
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR5: "The same COBOL word shall not be
      *> contained in a literal in more than one COBOL-WORDS directive
      *> within a single compilation group." The first directive has
      *> the word in capital letters with the EQUATE option, the second
      *> one in small letters with the UNDEFINE option. A literal
      *> "shall be evaluated as case-insensitive" (SR2), so the word is
      *> the same.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that compares the literals with their case, or only
      *> those of the same option.
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
<<     >>COBOL-WORDS UNDEFINE "display"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWORDS3.
       PROCEDURE DIVISION.
       MAIN-P.
           SHOW "SHOWN"
           STOP RUN.
