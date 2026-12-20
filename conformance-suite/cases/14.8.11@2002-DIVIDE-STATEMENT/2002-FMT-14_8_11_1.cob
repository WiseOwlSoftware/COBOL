      *>--- conformance-case
      *> id: 2002-FMT-14_8_11_1
      *> rules: [2002-FMT-14.8.11.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.1 (DIVIDE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 100.
       01 Q PIC 9(3) VALUE 0.
       01 R PIC 9(3) VALUE 0.
       01  A-E PIC ZZ9.
       01  Q-E PIC ZZ9.
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           DIVIDE 4 INTO A
           END-DIVIDE
           MOVE A TO A-E
           DISPLAY A-E
           DIVIDE 7 INTO 100 GIVING Q REMAINDER R
           END-DIVIDE
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E
           DIVIDE 100 BY 8 GIVING Q ROUNDED
           END-DIVIDE
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 0 INTO A
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-DIVIDE
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.
