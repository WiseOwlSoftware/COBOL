      *>--- conformance-case
      *> id: suite14-reserve-area-areas
      *> rules: [FMT-12.4.5.14.2, 2014-FMT-12.4.4.13.1,
      *>    2002-FMT-12.3.4.14.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_file_control_optional_words
      *> source-format: fixed
      *>---
      *> The format gives AREA or AREAS, one of the two at most.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W10DUOZO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QF ASSIGN TO "SUITSEQF"
<<             RESERVE 2 AREA AREAS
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
