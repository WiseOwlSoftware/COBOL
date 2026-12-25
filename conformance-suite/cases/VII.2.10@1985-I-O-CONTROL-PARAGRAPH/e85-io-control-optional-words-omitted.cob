      *>--- conformance-case
      *> id: e85-io-control-optional-words-omitted
      *> rules: [1985-FMT-VII.2.10.2]
      *> accept: [85]
      *> requires: [A.3-28, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.10.2, the general format of the I-O-CONTROL
      *> paragraph: TAPE and CONTAINS of the MULTIPLE FILE clause, the
      *> POSITION phrase, the END OF phrase before REEL and AREA and FOR
      *> of the SAME clause are optional. The paragraph below leaves them
      *> out. The program translates, and its files are written and read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DIOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S7DIOC1.DAT".
           SELECT F2 ASSIGN TO "S7DIOC2.DAT".
           SELECT F3 ASSIGN TO "S7DIOC3.DAT".
           SELECT F4 ASSIGN TO "S7DIOC4.DAT".
       I-O-CONTROL.
           RERUN ON F1 EVERY REEL OF F2
           SAME RECORD F3 F4
           MULTIPLE FILE F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F2.
           MOVE "REC2" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           READ F2 AT END DISPLAY "EARLY END".
           DISPLAY R2.
           CLOSE F2.
           STOP RUN.
