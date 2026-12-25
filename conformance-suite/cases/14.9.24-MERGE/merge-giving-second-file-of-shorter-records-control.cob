      *>--- conformance-case
      *> id: merge-giving-second-file-of-shorter-records-control
      *> rules: [SR-14.9.24.3-12, 2014-SR-14.9.23.2-12,
      *>    2002-SR-14.8.23.2-12, 1985-SR-XI.4.1.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-giving-second-file-of-shorter-records:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGS2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGS2CS.TMP".
           SELECT F1 ASSIGN TO "MRGGS2C1.DAT".
           SELECT F2 ASSIGN TO "MRGGS2C2.DAT".
           SELECT G1 ASSIGN TO "MRGGS2C3.DAT".
           SELECT G2 ASSIGN TO "MRGGS2C4.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  G1.
       01  T1 PIC X(4).
       FD  G2.
       01  T2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK
               USING F1 F2 GIVING G1 G2.
           DISPLAY "DONE".
           STOP RUN.
