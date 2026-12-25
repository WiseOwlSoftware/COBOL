      *>--- conformance-case
      *> id: GR-14_6_9_3-p1
      *> rules: [GR-14.6.9.3-p1, GR-14.6.9.3-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.3. Comparison of tables of unequal capacity. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
      *> O (2) is stored again when K is 2: its content was undefined
      *> while K was 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 N1 PIC 9(3) OCCURS DYNAMIC CAPACITY IN C1 FROM 0.
       01 G2.
          05 N2 PIC 9(3) OCCURS DYNAMIC CAPACITY IN C2 FROM 0.
       01 K PIC 9 VALUE 3.
       01 OG.
          05 O PIC 9(3) OCCURS 1 TO 3 DEPENDING ON K.
       PROCEDURE DIVISION.
       M.
           IF G1 = G2 DISPLAY "Z1 EQ" ELSE DISPLAY "Z1 NE".
           MOVE 1 TO N1(1).
           IF G1 > G2 DISPLAY "Z2 GT" ELSE DISPLAY "Z2 LE".
           MOVE 1 TO N2(1).
           MOVE 0 TO N2(2).
           IF G1 < G2 DISPLAY "N3 LT"
           ELSE IF G1 = G2 DISPLAY "N3 EQ" ELSE DISPLAY "N3 GT".
           IF G2 > G1 DISPLAY "N4 GT" ELSE DISPLAY "N4 LE".
           MOVE 2 TO N1(1).
           IF G1 > G2 DISPLAY "N5 GT" ELSE DISPLAY "N5 LE".
           MOVE 1 TO O(1). MOVE 0 TO O(2). MOVE 0 TO O(3).
           MOVE 1 TO K.
           IF G2 = OG DISPLAY "O7 EQ" ELSE DISPLAY "O7 NE".
           MOVE 2 TO K.
           MOVE 0 TO O(2).
           IF G2 = OG DISPLAY "O8 EQ" ELSE DISPLAY "O8 NE".
           STOP RUN.
