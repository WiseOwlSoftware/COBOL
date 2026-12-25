      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-1
      *> rules: [2002-SR-13.16.60.2-1, 2014-GR-13.18.62.3-4,
      *>    2014-SR-13.18.62.2-1, 2002-GR-13.16.60.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR1 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Literal-1 ... shall be valid as a sending operand for a MOVE
      *> ... ERROR and NO ERROR phrases take effect by executing an
      *> implicit MOVE statement; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 AMT      PIC 9(3).
       01 STAT-REC.
          05 AMT-STAT PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR FOR AMT.
          05 AMT-NUM  PIC 9
             VALIDATE-STATUS IS 7 WHEN ERROR FOR AMT.
       01 NUM-ED      PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO IN-REC
           MOVE SPACE TO AMT-STAT
           MOVE 0 TO AMT-NUM
           VALIDATE IN-REC
           MOVE AMT-NUM TO NUM-ED
           DISPLAY "STAT=" AMT-STAT
           DISPLAY "NUM=" NUM-ED
           STOP RUN.
