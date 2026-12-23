      *>--- conformance-case
      *> id: 2014-RV-15_75_2-3
      *> rules: [2014-RV-15.75.2-3, 2014-DOC-A.1-152]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.75.2 RV3 (SECONDS-PAST-MIDNIGHT function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPMPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC 9(5)V9(12).
       01  SX REDEFINES S.
           05 FILLER PIC X(11).
           05 D7 PIC X.
           05 TAIL PIC X(5).
       01  FINER PIC X VALUE "N".
       01  TICK PIC X VALUE "N".
       01  I PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I > 100000 OR TICK = "Y"
               MOVE FUNCTION SECONDS-PAST-MIDNIGHT TO S
               IF TAIL NOT = "00000" MOVE "Y" TO FINER END-IF
               IF D7 NOT = "0" MOVE "Y" TO TICK END-IF
           END-PERFORM
           DISPLAY "SEVENTH DIGIT USED=" TICK
           DISPLAY "FINER THAN SEVEN=" FINER
           STOP RUN.
