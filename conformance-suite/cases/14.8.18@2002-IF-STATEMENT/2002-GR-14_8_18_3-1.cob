      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-1
      *> rules: [2002-GR-14.8.18.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.3 GR1 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTRUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-VAL PIC 9 VALUE 1.
       01 B-VAL PIC 9 VALUE 0.
       01  B-VAL-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-VAL = 1
               DISPLAY "THEN-1"
               ADD 1 TO B-VAL
               DISPLAY "THEN-2"
           ELSE
               DISPLAY "ELSE"
               ADD 5 TO B-VAL
           END-IF
           MOVE B-VAL TO B-VAL-E
           DISPLAY "B=" B-VAL-E
           STOP RUN.
