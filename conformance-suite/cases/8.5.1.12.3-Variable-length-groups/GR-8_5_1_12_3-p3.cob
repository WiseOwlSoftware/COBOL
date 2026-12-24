      *>--- conformance-case
      *> id: GR-8_5_1_12_3-p3
      *> rules: [GR-8.5.1.12.3-p3]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.12.3. The sending side. An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 G1.
          05 T PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
       01 G2.
          05 U PIC X(2) OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
       01 G3.
          05 V PIC X(2) OCCURS 3.
       PROCEDURE DIVISION.
           MOVE "11" TO T(1)
           MOVE "22" TO T(2)
           MOVE G1 TO G2
           IF C2 = 2 DISPLAY "C2=2" ELSE DISPLAY "C2-BAD".
           DISPLAY "[" U(1) U(2) "]"
           IF G1 = G2 DISPLAY "EQ" ELSE DISPLAY "NE".
           MOVE "33" TO V(1)
           MOVE "44" TO V(2)
           MOVE "55" TO V(3)
           MOVE G3 TO G2
           IF C2 = 3 DISPLAY "C2=3" ELSE DISPLAY "C2-BAD".
           DISPLAY "[" U(1) U(2) U(3) "]"
           STOP RUN.
