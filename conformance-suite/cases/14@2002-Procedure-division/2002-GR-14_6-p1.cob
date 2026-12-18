      *>--- conformance-case
      *> id: 2002-GR-14_6-p1
      *> rules: [2002-GR-14.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 1.2.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 9.
       PROCEDURE DIVISION.
           ADD A TO B ROUNDED
           DISPLAY B
           ADD 1 TO C
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-ADD
           DISPLAY C
           STOP RUN.
