      *>--- conformance-case
      *> id: cobol-words-reserve-holds-in-the-second-program
      *> rules: [GR-7.3.10.4-5]
      *> flag: {kind: syntax, at: {from: 2023}, why: "A reserved word
      *>    is no user-defined word, by item 1 of the clause on COBOL
      *>    words"}
      *> control: cobol_words_reserve_and_a_second_program
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR5: "When the RESERVE option is used, then the
      *> content of literal-6 shall not be used as a user-defined word
      *> within this compilation group." The word is a data-name in the
      *> second program of the group.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that forgets the directive at the end of the first
      *> program.
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
           CALL "CWRSB"
           STOP RUN.
       END PROGRAM CWRSA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWRSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ZQX PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM CWRSB.
