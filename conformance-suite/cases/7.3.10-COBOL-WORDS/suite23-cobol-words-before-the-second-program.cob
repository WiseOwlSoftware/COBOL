      *>--- conformance-case
      *> id: suite23-cobol-words-before-the-second-program
      *> rules: [SR-7.3.10.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_cobol_words_before_the_first_program
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR1: "The COBOL-WORDS directive may be
      *> specified only before the first IDENTIFICATION DIVISION within
      *> a compilation group." The marked one stands before an
      *> IDENTIFICATION DIVISION, but the second of the group.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
           CALL "P3BCWB"
           STOP RUN.
       END PROGRAM P3BCWA.
<<     >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWB.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND"
           GOBACK.
       END PROGRAM P3BCWB.
