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
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO A B
           DISPLAY A
           DISPLAY B
           ADD A TO 4 GIVING C
           DISPLAY C
           ADD CORRESPONDING G1 TO G2
           DISPLAY X OF G2
           DISPLAY Y OF G2
           ADD 95 TO B
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-ADD
           DISPLAY B
           STOP RUN.
