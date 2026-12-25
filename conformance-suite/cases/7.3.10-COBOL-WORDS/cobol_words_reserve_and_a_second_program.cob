      *>--- conformance-case
      *> id: cobol_words_reserve_and_a_second_program
      *> rules: [GR-7.3.10.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> cobol-words-reserve-holds-in-the-second-program: the data-name
      *> of the second program is another word than the one the
      *> directive reserves (§2023:7.3.10.4 GR5).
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
       01 ZQY PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM CWRSB.
