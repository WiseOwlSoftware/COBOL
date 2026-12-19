      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-4
      *> rules: [2002-GR-14.8.1.3-4]
      *> accept: [2002]
      *> stdin: 2002-GR-14_8_1_3-4.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR4 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR4:
      *> "If identifier-1 references a zero-length item, all the
      *> characters of the transferred data are ignored." But the test
      *> DISPLAYs WS-N, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N            PIC 9 VALUE 0.
       01  WS-N-X          PIC X VALUE SPACE.
       01  BEFORE-ITEM     PIC X(3) VALUE "ABC".
       01  REC.
           05  R-CH        PIC X OCCURS 0 TO 5 TIMES
                           DEPENDING ON WS-N.
       01  AFTER-ITEM      PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT REC
           MOVE WS-N TO WS-N-X
           DISPLAY "BEFORE=" BEFORE-ITEM
           DISPLAY "AFTER=" AFTER-ITEM
           DISPLAY "N=" WS-N-X
           STOP RUN.
