      *>--- conformance-case
      *> id: 2002-SR-14_8_18_2-1
      *> rules: [2002-SR-14.8.18.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.2 SR1 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1
               DISPLAY "ONE"
               MOVE 3 TO B
               IF B = 3
                   DISPLAY "THREE"
               ELSE
                   DISPLAY "NOT THREE"
           ELSE
               DISPLAY "NOT ONE".
           DISPLAY "END"
           STOP RUN.
