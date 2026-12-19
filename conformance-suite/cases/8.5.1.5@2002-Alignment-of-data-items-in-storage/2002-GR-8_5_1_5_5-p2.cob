      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p2
      *> rules: [2002-GR-8.5.1.5.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: "alignment of the group shall be coincident with
      *> the first item when that item is a ... data item of class ...
      *> pointer" — the test DISPLAYs unedited numeric PT-NUM; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT-TYPE TYPEDEF STRONG.
          05 PT-PTR USAGE POINTER.
          05 PT-NUM PIC 9(4).
       01 PT-REC TYPE PT-TYPE.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 P3 USAGE POINTER.
       01 ED-NUM PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF PT-REC
           SET P2 TO ADDRESS OF PT-PTR OF PT-REC
           IF P1 = P2
               DISPLAY "COINCIDENT"
           ELSE
               DISPLAY "NOT COINCIDENT"
           END-IF
           SET P3 TO ADDRESS OF P2
           SET PT-PTR OF PT-REC TO ADDRESS OF P2
           MOVE 1234 TO PT-NUM OF PT-REC
           IF PT-PTR OF PT-REC = P3
               DISPLAY "PTR OK"
           ELSE
               DISPLAY "PTR BAD"
           END-IF
           MOVE PT-NUM OF PT-REC TO ED-NUM
           DISPLAY ED-NUM
           STOP RUN.
