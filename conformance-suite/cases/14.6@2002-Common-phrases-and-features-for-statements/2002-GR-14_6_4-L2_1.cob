      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L2_1
      *> rules: [2002-GR-14.6.4-L2.1, 2014-GR-14.7.4-2,
      *>    2014-GR-14.7.4-L2.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GRL2.1 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(3) VALUE 100.
       01 DIVISOR PIC 9 VALUE 0.
       01 RES-B PIC 9(3) VALUE 7.
       01 RES-C PIC 9(3) VALUE 8.
       01  RES-B-E PIC ZZ9.
       01  RES-C-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE DIVISOR INTO NUM GIVING RES-B RES-C
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE RES-B TO RES-B-E
           DISPLAY RES-B-E
           MOVE RES-C TO RES-C-E
           DISPLAY RES-C-E
           STOP RUN.
