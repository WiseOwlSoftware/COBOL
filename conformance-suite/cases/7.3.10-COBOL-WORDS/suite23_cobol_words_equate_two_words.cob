      *>--- conformance-case
      *> id: suite23_cobol_words_equate_two_words
      *> rules: [SR-7.3.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR5: "The same COBOL word shall not be
      *> contained in a literal in more than one COBOL-WORDS directive
      *> within a single compilation group." The two directives have
      *> four words. The control of
      *> suite23-one-word-equated-in-two-directives.
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
       >>COBOL-WORDS EQUATE "MOVE" WITH "SHEW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWE.
       PROCEDURE DIVISION.
       MAIN-P.
           SHOW "SHOWN"
           STOP RUN.
