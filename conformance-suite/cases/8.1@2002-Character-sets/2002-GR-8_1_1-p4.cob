      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p4
      *> rules: [2002-GR-8.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p4 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: never DISPLAY an unedited numeric item. LEN-ITEM
      *> PIC 9 is DISPLAYed, so its device form is the implementor's; it
      *> must go through a numeric-edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSETS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(5) USAGE DISPLAY VALUE "HELLO".
       01 N-ITEM PIC N(5) USAGE NATIONAL.
       01 B-ITEM PIC X(5) USAGE DISPLAY.
       01 LEN-ITEM PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION NATIONAL-OF(A-ITEM) TO N-ITEM
           MOVE FUNCTION DISPLAY-OF(N-ITEM) TO B-ITEM
           DISPLAY B-ITEM
           IF B-ITEM = A-ITEM
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           IF N-ITEM = A-ITEM
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           MOVE FUNCTION LENGTH(N-ITEM) TO LEN-ITEM
           DISPLAY LEN-ITEM
           STOP RUN.
