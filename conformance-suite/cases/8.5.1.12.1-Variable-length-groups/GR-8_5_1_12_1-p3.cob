      *>--- conformance-case
      *> id: GR-8_5_1_12_1-p3
      *> rules: [GR-8.5.1.12.1-p3, 2014-GR-8.5.1.9-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1. Redefinitions do not count toward the
      *> position of a dynamic table. An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds.
      *> Fails if groups whose variable-length items correspond and
      *> match are refused, or the values are not moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLREDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P PIC X(2) VALUE "ab".
          05 PR REDEFINES P PIC X(2).
          05 T OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
             10 TN PIC X(2).
             10 TR REDEFINES TN PIC X(2).
          05 Q PIC X VALUE "z".
       01 G2.
          05 P2 PIC X(2).
          05 U OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
             10 UN PIC X(2).
          05 Q2 PIC X.
       PROCEDURE DIVISION.
           MOVE "11" TO TN(1)
           MOVE "22" TO TN(2)
           MOVE G1 TO G2
           DISPLAY "[" P2 "][" UN(1) "][" UN(2) "][" Q2 "]"
           IF G1 = G2 DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
