      *>--- conformance-case
      *> id: sort-using-and-giving-same-sort-area
      *> rules: [SR-14.9.40.3-10, 2014-SR-14.9.36.2-10,
      *>    2002-SR-14.8.36.2-10, 1985-SR-XI.4.4.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1139-sort-same-sort-area-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR10 (§2014:14.9.36.2 SR10, §2002:14.8.36.2
      *> SR10, §1985:XI.4.4.3 SR9): "No pair of file-names in the same
      *> SORT statement may be specified in the same SAME SORT AREA"
      *> clause. The clause names F1 and F2, the USING and the GIVING
      *> file of the marked statement, and not its sort file SW. In the
      *> control it names F1 alone of the three.
      *> Fails if a compiler compares each file with file-name-1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139G.tmp".
           SELECT SW2 ASSIGN TO "PB1139Gs2.tmp".
           SELECT F1 ASSIGN TO "PB1139G1.dat".
           SELECT F2 ASSIGN TO "PB1139G2.dat".
           SELECT F3 ASSIGN TO "PB1139G3.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR SW2 F1 F2.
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
<<         SORT SW ASCENDING KEY SK USING F1 GIVING F2
           DISPLAY "DONE"
           STOP RUN.
