      *>--- conformance-case
      *> id: suite23-one-word-equated-in-two-directives
      *> rules: [SR-7.3.10.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_equate_two_words
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR5: "The same COBOL word shall not be
      *> contained in a literal in more than one COBOL-WORDS directive
      *> within a single compilation group." DISPLAY is still a
      *> reserved word after the first directive, and SHEW is none, so
      *> the marked line breaks no other rule of the directive (SR3,
      *> SR4).
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
<<     >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHEW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWE.
       PROCEDURE DIVISION.
       MAIN-P.
           SHOW "SHOWN"
           STOP RUN.
