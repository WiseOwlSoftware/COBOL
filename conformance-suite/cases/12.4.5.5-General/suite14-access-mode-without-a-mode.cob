      *>--- conformance-case
      *> id: suite14-access-mode-without-a-mode
      *> rules: [FMT-12.4.5.5.1, 2014-FMT-12.4.4.4.1,
      *>    2002-FMT-12.3.4.4.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_file_control_optional_words
      *> source-format: fixed
      *>---
      *> The format requires one of SEQUENTIAL, RANDOM and DYNAMIC after
      *> ACCESS; the next word begins another clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1J43D1H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QF ASSIGN TO "SUITSEQF"
<<             ACCESS MODE IS ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD QF.
       01 QR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT QF
           MOVE "A" TO QR
           WRITE QR
           CLOSE QF
           DISPLAY FS
           STOP RUN.
