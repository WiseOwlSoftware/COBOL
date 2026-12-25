      *>--- conformance-case
      *> id: GR-8_5_1_10_4-p2
      *> rules: [GR-8.5.1.10.4-p2, 2014-GR-8.5.1.7.3-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.10.4 p2: "If the sending operand is a figurative
      *> constant, the length of the sending operand is determined as
      *> specified in 8.3.3.6, Figurative constant values, General rule
      *> 3." By that rule ALL literal has "the length of literal-1" (A
      *> and C) and another figurative constant has one character (B).
      *> R  a receiver that is reference-modified keeps its length: the
      *>    third and fourth of six characters are replaced.
      *> S  STRING changes only the portion it stores to (§2023:
      *>    14.9.43.4 GR7).
      *> Fails if ALL "PQR" gives one character or fills the item up to
      *> its LIMIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 20.
       01 E PIC X(3) VALUE "pqr".
       PROCEDURE DIVISION.
           MOVE ALL "PQR" TO D
           DISPLAY "A[" D "]"
           MOVE "longlonglong" TO D
           MOVE QUOTE TO D
           DISPLAY "B[" D "]"
           MOVE ALL "Z" TO D
           DISPLAY "C[" D "]"
           MOVE "abcdef" TO D
           MOVE "XY" TO D (3:2)
           DISPLAY "R[" D "]"
           STRING "01" DELIMITED BY SIZE INTO D
           DISPLAY "S[" D "]"
           STOP RUN.
