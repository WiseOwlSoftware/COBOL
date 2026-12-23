      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_2-p1
      *> rules: [2014-GR-14.6.2.1.2.2-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.1.2.2 p1 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X EXTERNAL.
       PROCEDURE DIVISION.
       M-P.
           MOVE "A" TO X
           CALL "XII"
           DISPLAY "M " X
           CALL "XII"
           DISPLAY "M " X
           STOP RUN.
       END PROGRAM XIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XII IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X EXTERNAL.
       01 Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "I " X " " Y
           IF X = "A" MOVE "B" TO X ELSE MOVE "C" TO X END-IF
           MOVE "Z" TO Y
           GOBACK.
       END PROGRAM XII.
