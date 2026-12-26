      *>--- conformance-case
      *> id: merge-giving-indexed-prime-key-second
      *> rules: [SR-14.9.24.3-10, 2014-SR-14.9.23.2-10,
      *>    2002-SR-14.8.23.2-10, 1985-SR-XI.4.1.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-giving-indexed-prime-key-second-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR10: for an indexed file-name-4 the item of
      *> "the first specification of data-name-1" shall "occupy the same
      *> byte positions in its record as the data item associated with
      *> the prime record key for that file." (§2014:14.9.23.2 SR10,
      *> §2002:14.8.23.2 SR10 and §1985:XI.4.1.3 SR10 are the same rule.)
      *> IK is the characters 1 and 2 of the record of G1, as SK is of
      *> SR, but the first key is SV and SK is the second.
      *> Fails if a compiler is content with any key that lies there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7MRGK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7MRGKS.TMP".
           SELECT F1 ASSIGN TO "P7MRGK1.DAT".
           SELECT F2 ASSIGN TO "P7MRGK2.DAT".
           SELECT G1 ASSIGN TO "P7MRGK3.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 99.
           05  SV PIC 99.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  G1.
       01  T1.
           05  IK PIC XX.
           05  IV PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SV SK
<<             USING F1 F2 GIVING G1.
           DISPLAY "DONE".
           STOP RUN.
