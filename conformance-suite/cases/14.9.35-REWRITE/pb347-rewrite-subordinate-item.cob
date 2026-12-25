      *>--- conformance-case
      *> id: pb347-rewrite-subordinate-item
      *> rules: [SR-14.9.35.3-1, 2014-SR-14.9.33.2-1,
      *>    1985-SR-VII.4.5.3-2, 2002-SR-14.8.33.2-2]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb347-rewrite-subordinate-item-control
      *>---
      *> The leg of §1985:VII.4.5.3 SR2, §2002:14.8.33.2 SR2,
      *> §2014:14.9.33.2 SR1, §2023:14.9.35.3 SR1: an item subordinate
      *> to a record of the file section is no logical record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n5.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAAbbbbb" TO IO-REC.
           WRITE IO-REC.
           CLOSE IOF.
           OPEN I-O IOF.
           READ IOF AT END CONTINUE END-READ.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
<<         REWRITE IR-DATA.
           CLOSE IOF.
           STOP RUN.
