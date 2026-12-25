      *>--- conformance-case
      *> id: cobol-words-reserve-in-lower-case
      *> rules: [GR-7.3.10.4-1, GR-7.3.10.4-5]
      *> flag: {kind: syntax, at: {from: 2023}, why: "A reserved word
      *>    is no user-defined word, by item 1 of the clause on COBOL
      *>    words"}
      *> control: cobol_words_reserve_leaves_other_words
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR1: "The content of each literal shall be
      *> processed as case-insensitive". The directive reserves the
      *> word in lower-case letters, and the marked line has it in
      *> upper-case letters as a data-name, which GR5 does not allow.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS RESERVE "zqx"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ZQX PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ZQX
           STOP RUN.
