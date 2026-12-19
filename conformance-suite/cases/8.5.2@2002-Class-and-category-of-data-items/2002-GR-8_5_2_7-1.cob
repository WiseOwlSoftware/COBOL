      *>--- conformance-case
      *> id: 2002-GR-8_5_2_7-1
      *> rules: [2002-GR-8.5.2.7-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.7 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Suite rule: never DISPLAY an
      *> unedited numeric item. LEN-OUT PIC 9 is DISPLAYed directly; its
      *> device form is the implementor's (14.8.11.4 GR1). MOVE it to
      *> numeric-edited; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NAT-ITEM    PIC N(4).
       01  LEN-OUT     PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AB" TO NAT-ITEM
           MOVE FUNCTION LENGTH (NAT-ITEM) TO LEN-OUT
           DISPLAY "LEN " LEN-OUT
           IF NAT-ITEM = N"AB  "
               DISPLAY "PADDED"
           ELSE
               DISPLAY "NOT PADDED"
           END-IF
           STOP RUN.
