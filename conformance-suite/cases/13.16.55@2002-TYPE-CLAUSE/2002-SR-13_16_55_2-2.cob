      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-2
      *> rules: [2002-SR-13.16.55.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR2 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR2: a
      *> TYPE entry "shall not be followed immediately by a subordinate
      *> data description entry or a level 88 entry"; GR1/GR2 make
      *> FIRST-P a group with PA and PB; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF.
          05 PA PIC X(3).
          05 PB PIC X(2).
             88 PB-OK VALUE "34".
       01 REC1.
          05 FIRST-P TYPE PAIR-T.
          05 SECOND-P TYPE PAIR-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC12XYZ34" TO REC1
           DISPLAY FIRST-P
           DISPLAY PA OF SECOND-P
           DISPLAY PB OF FIRST-P
           IF PB-OK OF SECOND-P
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           STOP RUN.
