      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-7
      *> rules: [2002-SR-8.4.1.2.2-7, 2014-SR-8.4.1.2.2-7,
      *>    2014-SR-8.4.1.2.2-2, 2014-FMT-8.4.1.2.1,
      *>    2002-SR-8.4.1.2.2-2, SR-8.4.2.3.3-2, 2002-FMT-8.4.1.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.2 SR7 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs the unedited numeric
      *> items I (PIC 9) and TOT (PIC 99); their displayed form is the
      *> implementor's (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 VAL PIC 9.
                88 IS-FIVE VALUE 5.
       01 I PIC 9.
       01 IE PIC Z.
       01 TOT PIC 99.
       01 TOTE PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO VAL (1)
           MOVE 5 TO VAL (2)
           MOVE 3 TO VAL (3)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
              MOVE I TO IE
              IF IS-FIVE OF TBL (I)
                 DISPLAY "FIVE " IE
              ELSE
                 DISPLAY "OTHER " IE
              END-IF
           END-PERFORM
           COMPUTE TOT = FUNCTION SUM (VAL (ALL))
           MOVE TOT TO TOTE
           DISPLAY TOTE
           STOP RUN.
