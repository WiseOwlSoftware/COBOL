      *>--- conformance-case
      *> id: 2002-GR-14_5_8-2
      *> rules: [2002-GR-14.5.8-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How does the implementor align data moved into a FLOAT-LONG
      *> receiver, and does that alignment have any observable effect a
      *> conforming program could DISPLAY? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-LONG    USAGE FLOAT-LONG.
       01  N-OUT     PIC 9.9.
       01  N-INT     PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2.5 TO F-LONG
           IF F-LONG = 2.5
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE F-LONG TO N-OUT
           DISPLAY N-OUT
           MOVE 12 TO F-LONG
           MOVE F-LONG TO N-INT
           DISPLAY N-INT
           STOP RUN.
