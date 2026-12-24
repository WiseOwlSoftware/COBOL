      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-1
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.4.4.2-5,
      *>    2014-SR-13.18.24.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.2 SR1: "If more than one record description
      *> entry is associated with a file description entry in which the
      *> FORMAT clause is specified, each of these record description
      *> entries shall contain a SELECT WHEN clause." The legal side:
      *> the file has a FORMAT clause and two record description
      *> entries, and each has a SELECT WHEN clause. The program is
      *> accepted and writes a record of each. The test
      *> 2002-SR-13_16_22_2-1-2 holds the refusal of two entries
      *> without the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 FORMAT CHARACTER DATA
           RECORD CONTAINS 6 TO 8 CHARACTERS.
       01  REC-ONE SELECT WHEN TYPE-A.
           05 R1-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 R1-DATA PIC X(5).
       01  REC-TWO SELECT WHEN OTHER.
           05 R2-TYPE PIC X.
           05 R2-NUM  PIC 9(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO R1-TYPE
           MOVE "HELLO" TO R1-DATA
           WRITE REC-ONE
           MOVE "B" TO R2-TYPE
           MOVE 42 TO R2-NUM
           WRITE REC-TWO
           CLOSE F1
           DISPLAY "WRITTEN"
           STOP RUN.
