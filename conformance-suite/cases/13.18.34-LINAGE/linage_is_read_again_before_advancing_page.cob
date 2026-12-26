      *>--- conformance-case
      *> id: linage_is_read_again_before_advancing_page
      *> rules: [GR-13.18.34.4-6, 2014-GR-13.18.34.3-6,
      *>    2002-GR-13.16.32.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.4 GR6b (§2014:13.18.34.3 GR6b, §2002:13.16.32.3
      *> GR6b): the value of a data-name of the LINAGE clause is taken
      *> "During the execution of a WRITE statement that is specified
      *> with the ADVANCING PAGE phrase", here BEFORE ADVANCING PAGE.
      *> The page size W-N is 5 at the OPEN and 3 when B is written
      *> BEFORE ADVANCING PAGE, so page 2 has 3 lines. C is on line 2
      *> of it, and D, two lines after C, would be on line 4: the page
      *> overflows and D is on line 1 of page 3.
      *> Fails if the new value is taken by AFTER ADVANCING PAGE alone:
      *> page 2 has 5 lines then, and LINAGE-COUNTER is 4 after D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3LNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "p7b3lng.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS W-N LINES.
       01  R PIC X.
       WORKING-STORAGE SECTION.
       01  W-N PIC 9 VALUE 5.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P
           MOVE "A" TO R
           WRITE R AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO W-E
           DISPLAY "A " W-E
           MOVE 3 TO W-N
           MOVE "B" TO R
           WRITE R BEFORE ADVANCING PAGE
           MOVE LINAGE-COUNTER TO W-E
           DISPLAY "B " W-E
           MOVE "C" TO R
           WRITE R AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO W-E
           DISPLAY "C " W-E
           MOVE "D" TO R
           WRITE R AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO W-E
           DISPLAY "D " W-E
           CLOSE P
           STOP RUN.
