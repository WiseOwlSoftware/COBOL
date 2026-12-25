      *>--- conformance-case
      *> id: read-random-into-beside-numeric-record
      *> rules: [2002-SR-14.8.29.2-1, 2014-SR-14.9.29.2-1,
      *>    SR-14.9.30.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-random-into-beside-numeric-record-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR1, §2014:14.9.29.2 SR1 and §2023:14.9.30.3
      *> SR1 stand under ALL FORMATS: with two record descriptions the
      *> INTO phrase asks for "an alphanumeric group item or an
      *> elementary item of category alphanumeric or category national"
      *> in b). The marked random READ statement reads a file whose
      *> second record is numeric. A compiler that checks the INTO
      *> phrase of a sequential READ only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RIN.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       01  FN PIC 9(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " W.
           CLOSE F.
           STOP RUN.
