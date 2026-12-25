      *>--- conformance-case
      *> id: cobol-words-reserve-rejects
      *> rules: [GR-7.3.10.4-5]
      *> flag: {kind: syntax, at: {from: 2023}, why: "A reserved word
      *>    is no user-defined word, by item 1 of the clause on COBOL
      *>    words"}
      *> control: cobol_words_reserve_leaves_other_words
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the
      *> content of literal-6 shall not be used as a user-defined word
      *> within this compilation group." The directive makes ZQX a
      *> reserved word, and the marked line has it as a data-name.
      *> "Reserved words shall not be used as user-defined words or
      *> system-names" (§2023:8.3.2.1 item 1).
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ZQX PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ZQX
           STOP RUN.
