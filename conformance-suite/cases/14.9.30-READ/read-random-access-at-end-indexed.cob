      *>--- conformance-case
      *> id: read-random-access-at-end-indexed
      *> rules: [2002-SR-14.8.29.2-6, 2014-SR-14.9.29.2-5,
      *>    SR-14.9.30.3-6, 1985-SR-IX.4.5.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: read-random-access-at-end-indexed-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR6: "Format 2 is used for files in random
      *> access mode", and the AT END phrase belongs to format 1. The
      *> later editions name the phrase: §2002:14.8.29.2 SR6,
      *> §2014:14.9.29.2 SR5, §2023:14.9.30.3 SR6. The indexed twin of
      *> read-random-access-at-end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RAE.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO FK.
<<         READ F AT END DISPLAY "NONE" END-READ.
           CLOSE F.
           STOP RUN.
