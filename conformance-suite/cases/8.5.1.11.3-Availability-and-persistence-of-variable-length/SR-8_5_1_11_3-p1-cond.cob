      *>--- conformance-case
      *> id: SR-8_5_1_11_3-p1-cond
      *> rules: [SR-8.5.1.11.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.11.3. A condition-name on a dynamic-length item. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DL PIC X DYNAMIC LENGTH LIMIT 9.
          88 DL-AB VALUE "ab".
       01 S PIC X(9) VALUE "11,22".
       01 A PIC X(4).
       01 B PIC X(4).
       01 G.
          05 T PIC X(3) OCCURS DYNAMIC CAPACITY IN C FROM 0
             INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "x" TO DL
           SET DL-AB TO TRUE
           IF DL-AB DISPLAY "88[" DL "]" ELSE DISPLAY "88NO".
           MOVE "," TO DL
           UNSTRING S DELIMITED BY DL INTO A B
           DISPLAY "U[" A "][" B "]"
           STRING "xy,z" DELIMITED BY DL INTO A
           DISPLAY "S[" A "]"
           MOVE "bb" TO T(1)
           MOVE "aa" TO T(2)
           INITIALIZE G
           DISPLAY "I[" T(1) "][" T(2) "]"
           STOP RUN.
