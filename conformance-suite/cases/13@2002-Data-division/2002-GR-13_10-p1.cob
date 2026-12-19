      *>--- conformance-case
      *> id: 2002-GR-13_10-p1
      *> rules: [2002-GR-13.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.10 p1 (Data division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1 REC-A.
         05 A-1 PIC X(3) VALUE "ABC".
         05 A-2 PIC 9(2) VALUE 42.
       01 REC-B PIC X(5).
       01  A-2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE REC-A TO REC-B
           DISPLAY REC-B
           DISPLAY A-1
           MOVE A-2 TO A-2-E
           DISPLAY A-2-E
           STOP RUN.
