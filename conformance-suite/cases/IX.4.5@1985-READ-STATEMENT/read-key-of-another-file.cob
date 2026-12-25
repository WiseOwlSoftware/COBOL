      *>--- conformance-case
      *> id: read-key-of-another-file
      *> rules: [2002-SR-14.8.29.2-10, 2014-SR-14.9.29.2-9,
      *>    SR-14.9.30.3-11, 1985-SR-IX.4.5.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: read-key-of-another-file-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR2: "Data-name-1 must be the name of a data
      *> item specified as a record key associated with file-name-1."
      *> The KEY phrase of the marked READ statement of F names the
      *> record key of G. A compiler that asks whether the item is a
      *> record key of any file accepts it. The later editions:
      *> §2002:14.8.29.2 SR10, §2014:14.9.29.2 SR9, §2023:14.9.30.3
      *> SR11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RKO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RKOF.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
           SELECT G ASSIGN TO "A3RKOG.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X(4).
           05 FV PIC X(4).
       FD  G.
       01  GR.
           05 GK PIC X(4).
           05 GV PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT G.
           CLOSE G.
           OPEN OUTPUT F.
           MOVE "0001AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F G.
           MOVE "0001" TO FK.
           MOVE "0001" TO GK.
<<         READ F KEY IS GK INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " FV.
           CLOSE F G.
           STOP RUN.
