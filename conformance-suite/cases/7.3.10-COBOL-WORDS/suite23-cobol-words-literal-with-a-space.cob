      *>--- conformance-case
      *> id: suite23-cobol-words-literal-with-a-space
      *> rules: [SR-7.3.10.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_undefine_and_reserve
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR2: "Each literal shall be an alphanumeric
      *> literal, shall not be specified in hexadecimal-alphanumeric
      *> format, shall not contain a space character, and shall be
      *> evaluated as case-insensitive." The marked one ends with a
      *> space.
      *> Fails if the marked line is accepted in silence.
<<     >>COBOL-WORDS UNDEFINE "REMOVAL "
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CWU.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
