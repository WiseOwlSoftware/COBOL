      *>--- conformance-case
      *> id: GR-8_5_1_10_4-p2
      *> rules: [GR-8.5.1.10.4-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.10.4. A reference-modified receiver. An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds.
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
