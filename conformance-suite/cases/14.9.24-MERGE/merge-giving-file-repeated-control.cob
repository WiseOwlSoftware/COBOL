      *>--- conformance-case
      *> id: merge-giving-file-repeated-control
      *> rules: [SR-14.9.24.3-7, 2014-SR-14.9.23.2-7,
      *>    2002-SR-14.8.23.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-giving-file-repeated: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGG2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGG2Cs.tmp".
           SELECT F1 ASSIGN TO "MRGGG2C1.dat".
           SELECT F2 ASSIGN TO "MRGGG2C2.dat".
           SELECT F3 ASSIGN TO "MRGGG2C3.dat".
           SELECT F4 ASSIGN TO "MRGGG2C4.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3 F4.
           DISPLAY "DONE".
           STOP RUN.
