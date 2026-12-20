      *>--- conformance-case
      *> id: 2002-FMT-14_8_2_1
      *> rules: [2002-FMT-14.8.2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.1 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 5.
       01 B PIC 99 VALUE 10.
       01 C PIC 99 VALUE 0.
       01 G1.
           05 X PIC 99 VALUE 1.
           05 Y PIC 99 VALUE 2.
       01 G2.
           05 X PIC 99 VALUE 10.
           05 Y PIC 99 VALUE 20.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO A B
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           ADD A TO 4 GIVING C
           MOVE C TO C-E
           DISPLAY C-E
           ADD CORRESPONDING G1 TO G2
           MOVE X OF G2 TO X-E1
           DISPLAY X-E1
           MOVE Y OF G2 TO Y-E1
           DISPLAY Y-E1
           ADD 95 TO B
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-ADD
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
