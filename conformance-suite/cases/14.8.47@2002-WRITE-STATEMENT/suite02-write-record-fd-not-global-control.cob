      *>--- conformance-case
      *> id: suite02-write-record-fd-not-global-control
      *> rules: [2002-SR-14.8.47.2-20]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-write-record-fd-not-global-flagged: the
      *> program with the GLOBAL clause in the file description entry.
      *> It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3GLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "TW3GLC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS GLOBAL.
       01  SREC IS GLOBAL PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3GLCW.
       PROCEDURE DIVISION.
       WR.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM TW3GLCW.
       END PROGRAM TW3GLC.
