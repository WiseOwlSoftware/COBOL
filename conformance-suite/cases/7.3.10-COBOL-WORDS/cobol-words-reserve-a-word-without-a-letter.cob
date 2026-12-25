      *>--- conformance-case
      *> id: cobol-words-reserve-a-word-without-a-letter
      *> rules: [SR-7.3.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR4: "The content of each of these literals
      *> shall be a COBOL word that meets the requirements for a
      *> user-defined data-name as specified in 8.3.2.2, User-defined
      *> words." 12-3 is a COBOL word and could be a paragraph-name,
      *> but a data-name contains a letter.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that looks only at the form of a COBOL word.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
<<     >>COBOL-WORDS RESERVE "12-3"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWD.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
