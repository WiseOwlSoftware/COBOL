      *>--- conformance-case
      *> id: 2014-GR-13_18_5_3-3
      *> rules: [GR-13.18.5.4-3, 2014-GR-13.18.5.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.5.3 GR3 (BASED clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.5.4 GR3 has the same text. Fails if a reference to
      *> the subject or to an item subordinate to it does not raise the
      *> condition while the address is NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSGR.
      * 2014 13.18.5.3 GR3: a based group whose address is NULL. An
      * item subordinate to it sent and received, and the subject
      * received, each set EC-DATA-PTR-NULL; with an address none does.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "WWWW".
       01 V PIC X(4) VALUE "VVVV".
       01 G BASED.
          05 A PIC X(2).
          05 B PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
           DISPLAY "SUBORDINATE SENT"
           MOVE B TO W
           DISPLAY "SUBORDINATE RECEIVED"
           MOVE "ZZ" TO B
           DISPLAY "SUBJECT RECEIVED"
           MOVE "ZZZZ" TO G
           DISPLAY "W=" W
           SET ADDRESS OF G TO ADDRESS OF V
           DISPLAY "WITH AN ADDRESS"
           MOVE "ZZ" TO B
           DISPLAY "V=" V
           STOP RUN.
