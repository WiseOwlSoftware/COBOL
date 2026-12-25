      *>--- conformance-case
      *> id: pb1139-sort-giving-same-area-control
      *> rules: [SR-14.9.40.3-10, 2014-SR-14.9.36.2-10,
      *>    2002-SR-14.8.36.2-10, 1985-SR-XI.4.4.3-9, FMT-14.9.40.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb1139-sort-giving-same-area: the GIVING files are
      *> not named in one SAME AREA clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139H.tmp".
           SELECT SW2 ASSIGN TO "PB1139Hs2.tmp".
           SELECT F1 ASSIGN TO "PB1139H1.dat".
           SELECT F2 ASSIGN TO "PB1139H2.dat".
           SELECT F3 ASSIGN TO "PB1139H3.dat".
       I-O-CONTROL.
           SAME AREA FOR F2 F1.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "1234" TO R1
           WRITE R1
           CLOSE F1
           SORT SW ASCENDING KEY SK USING F1 GIVING F2 F3
           DISPLAY "DONE"
           STOP RUN.
