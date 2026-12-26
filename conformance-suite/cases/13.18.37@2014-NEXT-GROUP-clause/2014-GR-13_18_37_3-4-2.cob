      *>--- conformance-case
      *> id: 2014-GR-13_18_37_3-4-2
      *> rules: [2014-GR-13.18.37.3-4, 2002-GR-13.16.35.3-4,
      *>    GR-13.18.37.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.37.3 GR4a (§2002:13.16.35.3 GR4a, §2023:13.18.37.4
      *> GR4a): when LINE-COUNTER is not less than the absolute NEXT
      *> GROUP integer, "integer-1 is placed in a save location and
      *> LINE-COUNTER is set equal to the FOOTING integer". 1.: "If the
      *> next body group begins with an absolute LINE clause without
      *> the NEXT PAGE phrase, the save location is moved to
      *> LINE-COUNTER and the page fit test is re-applied before the
      *> first line of the body group is printed."
      *> D1 is on line 8, and its NEXT GROUP integer is 6: 6 is saved
      *> and LINE-COUNTER is 12, the FOOTING integer. So the page
      *> advances before D2. LINE-COUNTER is 6 then, and D2, whose line
      *> is 7, fits: it is on line 7 of page 2.
      *> Fails if a group with an absolute LINE clause takes a second
      *> page advance without the test: PAGE-COUNTER is 3 then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGGR4A1ABSOLUTEFITS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ng42.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-PC-E PIC 9B.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE NEXT GROUP 6.
           02  LINE 8.
               03  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
           02  LINE 7.
               03  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1. PERFORM SHOW.
           GENERATE D2. PERFORM SHOW.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE PAGE-COUNTER TO WS-PC-E.
           MOVE LINE-COUNTER TO WS-LC-E.
           DISPLAY "P" WS-PC-E "L" WS-LC-E.
