      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p6
      *> rules: [2002-GR-8.5.3-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p6 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       LINKAGE SECTION.
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
           DISPLAY PT-X OF LK-PT
           DISPLAY PT-Y OF LK-PT
           MOVE 456 TO PT-X OF LK-PT
           MOVE "WXYZ" TO PT-Y OF LK-PT
           GOBACK.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  MY-PT TYPE PT-TYPE.
       PROCEDURE DIVISION.
           MOVE 123 TO PT-X OF MY-PT
           MOVE "ABCD" TO PT-Y OF MY-PT
           CALL SUBPROG USING MY-PT
           DISPLAY PT-X OF MY-PT
           DISPLAY PT-Y OF MY-PT
           STOP RUN.
       END PROGRAM MAINPROG.
