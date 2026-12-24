      *>--- conformance-case
      *> id: suite23-cobol-words-reserve-no-word
      *> rules: [SR-7.3.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR4: "The content of each of these literals
      *> shall be a COBOL word that meets the requirements for a
      *> user-defined data-name". A word does not end with a hyphen
      *> (§2023:8.3.2.1).
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
<<     >>COBOL-WORDS RESERVE "ZQX-"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
