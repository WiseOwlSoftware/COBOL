      *>--- conformance-case
      *> id: 2002-GR-14_4-p1
      *> rules: [2002-GR-14.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. WS-N
      *> is PIC 9(3) and is DISPLAYed directly; it must be MOVEd to a
      *> numeric-edited item first; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STMT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 7.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-N
           MULTIPLY 2 BY WS-N
           SUBTRACT 5 FROM WS-N
           MOVE WS-N TO WS-E
           DISPLAY "N=" WS-E
           INITIALIZE WS-N
           MOVE WS-N TO WS-E
           DISPLAY "N=" WS-E
           STOP RUN.
