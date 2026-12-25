      *>--- conformance-case
      *> id: cobol-words-one-new-word-in-two-directives
      *> rules: [SR-7.3.10.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_equate_two_words
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR5: "The same COBOL word shall not be contained
      *> in a literal in more than one COBOL-WORDS directive within a
      *> single compilation group." The shared word is SHOW, the new
      *> word of both directives; DISPLAY and ACCEPT stand in one
      *> directive each.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that records only the reserved words of the earlier directives.
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
<<     >>COBOL-WORDS EQUATE "ACCEPT" WITH "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103CWN.
       PROCEDURE DIVISION.
       MAIN-P.
           SHOW "SHOWN"
           STOP RUN.
