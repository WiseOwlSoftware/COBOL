      *>--- conformance-case
      *> id: 2002-AR-15_13_2-2
      *> rules: [2002-AR-15.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13.2 AR2 (CHAR function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Names
      *> its own computer-name THIS-MACHINE and DISPLAYs the unedited
      *> numeric WS-N; both break the suite's portability rules. Its
      *> expected values are right for STANDARD-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARAR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 999.
       01 WS-E PIC ZZ9.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(66) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(49) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION CHAR(98) TO WS-C
           DISPLAY WS-C
           MOVE FUNCTION ORD(FUNCTION CHAR(1)) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           MOVE FUNCTION ORD(FUNCTION CHAR(128)) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
