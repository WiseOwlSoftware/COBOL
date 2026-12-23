      *>--- conformance-case
      *> id: 2002-GR-14_5_10-1-implicit-close
      *> rules: [2002-GR-14.5.10-1, 2014-GR-14.6.10-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> output-file: {name: W6KEPT.DAT, expected: 2002-GR-14_5_10-1-implicit-close.dat}
      *>---
      *> §2002:14.5.10 GR1: at the termination of the run unit an implicit
      *> CLOSE is executed for each file in the open mode, and no declarative
      *> of such a file is executed. KEPT-FILE is never closed: W6KEPT.DAT
      *> must hold both records afterwards, which fails if the records are
      *> left unwritten, and the USE procedure's line must not be displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6KEPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEPT-FILE ASSIGN TO "W6KEPT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  KEPT-FILE.
       01  KEPT-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-KEPT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON KEPT-FILE.
       USE-KEPT-P.
           DISPLAY "USE PROCEDURE OF KEPT-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT KEPT-FILE
           MOVE "RECORD-1" TO KEPT-REC
           WRITE KEPT-REC
           MOVE "RECORD-2" TO KEPT-REC
           WRITE KEPT-REC
           DISPLAY "STOPPING WITH FILE OPEN"
           STOP RUN.
