      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-7
      *> rules: [2002-SR-8.4.1.2.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR7 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 VAL PIC 9.
                88 IS-FIVE VALUE 5.
       01 I PIC 9.
       01 TOT PIC 99.
       PROCEDURE DIVISION.
           MOVE 1 TO VAL (1)
           MOVE 5 TO VAL (2)
           MOVE 3 TO VAL (3)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
              IF IS-FIVE OF TBL (I)
                 DISPLAY "FIVE " I
              ELSE
                 DISPLAY "OTHER " I
              END-IF
           END-PERFORM
           COMPUTE TOT = FUNCTION SUM (VAL (ALL))
           DISPLAY TOT
           STOP RUN.
