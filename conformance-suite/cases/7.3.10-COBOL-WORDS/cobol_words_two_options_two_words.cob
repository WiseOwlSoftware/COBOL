      *>--- conformance-case
      *> id: cobol_words_two_options_two_words
      *> rules: [SR-7.3.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of cobol-words-one-word-in-two-options-and-cases:
      *> the second directive has another word (§2023:7.3.10.3 SR5).
       >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
       >>COBOL-WORDS UNDEFINE "removal"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWORDS3C.
       PROCEDURE DIVISION.
       MAIN-P.
           SHOW "SHOWN"
           STOP RUN.
