      *>--- conformance-case
      *> id: suite14-lock-mode-third-word
      *> rules: [FMT-12.4.5.9.2, 2014-FMT-12.4.4.8.1,
      *>    2002-FMT-12.3.4.8.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_file_control_optional_words
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The format gives MANUAL and AUTOMATIC, and no third mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W10OS8TL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QF ASSIGN TO "SUITSEQF"
<<             LOCK MODE IS EXCLUSIVE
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
