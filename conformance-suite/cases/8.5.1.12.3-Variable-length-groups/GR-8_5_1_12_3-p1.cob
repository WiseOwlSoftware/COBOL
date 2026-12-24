      *>--- conformance-case
      *> id: GR-8_5_1_12_3-p1
      *> rules: [GR-8.5.1.12.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.12.3. MOVE between variable-length groups described
      *> differently. An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC X DYNAMIC LENGTH LIMIT 100.
          05 T OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
             10 TA PIC X DYNAMIC LENGTH.
             10 TB PIC X(2).
          05 Z PIC X(2).
       01 G2.
          05 B PIC X DYNAMIC LENGTH LIMIT 3.
          05 U OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
             10 UA PIC X DYNAMIC LENGTH LIMIT 2.
             10 UB PIC X(2).
          05 Y PIC X(2).
       PROCEDURE DIVISION.
           MOVE "abcde" TO A
           MOVE "zzzz" TO TA(1)
           MOVE "q1" TO TB(1)
           MOVE "ww" TO Z
           MOVE G1 TO G2
           DISPLAY "[" B "][" UA(1) "][" UB(1) "][" Y "]"
           STOP RUN.
