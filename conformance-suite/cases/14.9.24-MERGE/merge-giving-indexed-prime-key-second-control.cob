      *>--- conformance-case
      *> id: merge-giving-indexed-prime-key-second-control
      *> rules: [SR-14.9.24.3-10, 2014-SR-14.9.23.2-10,
      *>    2002-SR-14.8.23.2-10, 1985-SR-XI.4.1.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-giving-indexed-prime-key-second:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7MRGKC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7MRGKCS.TMP".
           SELECT F1 ASSIGN TO "P7MRGKC1.DAT".
           SELECT F2 ASSIGN TO "P7MRGKC2.DAT".
           SELECT G1 ASSIGN TO "P7MRGKC3.DAT"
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
           MERGE SW ASCENDING KEY SK SV
               USING F1 F2 GIVING G1.
           DISPLAY "DONE".
           STOP RUN.
