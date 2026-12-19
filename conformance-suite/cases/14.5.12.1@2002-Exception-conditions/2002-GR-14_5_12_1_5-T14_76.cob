      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_76
      *> rules: [2002-GR-14.5.12.1.5-T14.76]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 76 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: never DISPLAY an unedited numeric
      *> item. I (PIC 9) and S (PIC 99) are DISPLAYed directly, so their
      *> device form is the implementor's (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-PERFORM-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 0.
       01 S PIC 99 VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 3 BY -1 UNTIL I = 1
               MOVE I TO E
               DISPLAY "I=" E
               ADD I TO S
           END-PERFORM
           MOVE S TO E
           DISPLAY "S=" E
           MOVE I TO E
           DISPLAY "END I=" E
           STOP RUN.
