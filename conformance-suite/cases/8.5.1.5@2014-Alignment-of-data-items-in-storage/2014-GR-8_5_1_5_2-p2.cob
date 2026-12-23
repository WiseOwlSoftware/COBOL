      *>--- conformance-case
      *> id: 2014-GR-8_5_1_5_2-p2
      *> rules: [2014-GR-8.5.1.5.2-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.5.2 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 X1 PIC X VALUE "X".
          05 NG GROUP-USAGE NATIONAL.
             10 N1 PIC N(2) VALUE N"AB".
             10 N2 PIC N VALUE N"C".
       01 T TYPEDEF STRONG.
          05 TX PIC X.
          05 TG.
             10 TN PIC N(2).
             10 TA PIC X.
       01 S TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ADDRESS OF NG = ADDRESS OF N1
               DISPLAY "NATIONAL SAME"
           ELSE
               DISPLAY "NATIONAL DIFFERENT"
           END-IF
           IF FUNCTION BYTE-LENGTH(TG OF S)
               = FUNCTION BYTE-LENGTH(TN OF S) + 1
               DISPLAY "STRONG SAME"
           ELSE
               DISPLAY "STRONG DIFFERENT"
           END-IF
           STOP RUN.
