      *>--- conformance-case
      *> id: suite23_cobol_words_before_the_first_program
      *> rules: [SR-7.3.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR1: "The COBOL-WORDS directive may be
      *> specified only before the first IDENTIFICATION DIVISION within
      *> a compilation group." The directive stands before the first
      *> program of a group of two. The control of
      *> suite23-cobol-words-before-the-second-program.
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
           CALL "P3BCWB"
           STOP RUN.
       END PROGRAM P3BCWA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWB.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM P3BCWB.
