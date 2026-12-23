      *>--- conformance-case
      *> id: 2014-RV-15_34_3-2
      *> rules: [2014-RV-15.34.3-2, 2014-RV-15.34.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.34.3 RV2 (FORMATTED-CURRENT-DATE function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCDPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(30).
       01  FINER PIC X VALUE "N".
       01  TICK PIC X VALUE "N".
       01  I PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I > 100000 OR TICK = "Y"
               MOVE FUNCTION FORMATTED-CURRENT-DATE
                   ("YYYYMMDDThhmmss.sssssssss+hhmm") TO S
               IF S(23:2) NOT = "00" MOVE "Y" TO FINER END-IF
               IF S(22:1) NOT = "0" MOVE "Y" TO TICK END-IF
           END-PERFORM
           DISPLAY "SEVENTH DIGIT USED=" TICK
           DISPLAY "FINER THAN SEVEN=" FINER
           STOP RUN.
