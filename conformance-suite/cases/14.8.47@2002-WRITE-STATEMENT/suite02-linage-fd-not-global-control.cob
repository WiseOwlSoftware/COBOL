      *>--- conformance-case
      *> id: suite02-linage-fd-not-global-control
      *> rules: [2002-SR-14.8.47.2-20]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> The control of suite02-linage-fd-not-global-flagged: the
      *> program with the GLOBAL clause in the file description entry.
      *> It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3LNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "TW3LNC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS GLOBAL
           LINAGE IS 10 LINES WITH FOOTING AT 8.
       01  SREC IS GLOBAL PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3LNCW.
       PROCEDURE DIVISION.
       WR.
           WRITE SREC AT END-OF-PAGE DISPLAY "EOP".
           EXIT PROGRAM.
       END PROGRAM TW3LNCW.
       END PROGRAM TW3LNC.
