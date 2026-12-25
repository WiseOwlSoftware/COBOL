      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-6
      *> rules: [2002-GR-14.8.46.3-6, 2014-GR-14.9.46.3-6,
      *>    2002-GR-14.8.46.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR6 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Stage two: DESTINATION clauses ... cause the values of the data
      *> items to be moved to the receiving data items according to the
      *> rules for the MOVE statement; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM PIC 9(5) VALUE 0.
       01 OUT-ED PIC Z(4)9.
       01 OUT-TXT PIC X(4) VALUE "ZZZZ".
       01 IN-REC.
          05 IN-NUM PIC 9(3) VALUE 42 DESTINATION IS OUT-NUM.
          05 IN-TXT PIC X(2) VALUE "AB" DESTINATION IS OUT-TXT.
       PROCEDURE DIVISION.
           MOVE OUT-NUM TO OUT-ED
           DISPLAY "[" OUT-ED "]"
           DISPLAY "[" OUT-TXT "]"
           VALIDATE IN-REC
           MOVE OUT-NUM TO OUT-ED
           DISPLAY "[" OUT-ED "]"
           DISPLAY "[" OUT-TXT "]"
           STOP RUN.
