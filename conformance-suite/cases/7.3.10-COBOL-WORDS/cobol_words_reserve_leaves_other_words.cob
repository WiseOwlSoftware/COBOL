      *>--- conformance-case
      *> id: cobol_words_reserve_leaves_other_words
      *> rules: [GR-7.3.10.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the
      *> content of literal-6 shall not be used as a user-defined word
      *> within this compilation group." The directive reserves ZQX; the
      *> data-name is ZQY.
      *> The control of cobol-words-reserve-rejects.
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZQY PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ZQY
           STOP RUN.
