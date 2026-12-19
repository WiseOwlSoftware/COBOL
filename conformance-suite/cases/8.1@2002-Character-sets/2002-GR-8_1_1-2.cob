      *>--- conformance-case
      *> id: 2002-GR-8_1_1-2
      *> rules: [2002-GR-8.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 GR2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATBYT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(1).
       01 N5 PIC N(5).
       01 B1 PIC 9(4).
       01 B5 PIC 9(4).
       01 BL PIC 9(4).
       01 Q PIC 9(4).
       01 R PIC 9(4).
       01  Q-E PIC ZZZ9.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE B1 = FUNCTION BYTE-LENGTH(N1)
           COMPUTE B5 = FUNCTION BYTE-LENGTH(N5)
           DIVIDE B5 BY B1 GIVING Q REMAINDER R
           MOVE Q TO Q-E
           DISPLAY Q-E
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE BL = FUNCTION BYTE-LENGTH(N"AZ09 ")
           DIVIDE BL BY B1 GIVING Q REMAINDER R
           MOVE Q TO Q-E
           DISPLAY Q-E
           MOVE R TO R-E
           DISPLAY R-E
           IF BL = B5
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF
           STOP RUN.
