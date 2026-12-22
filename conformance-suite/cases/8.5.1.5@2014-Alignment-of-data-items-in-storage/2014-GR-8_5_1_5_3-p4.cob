      *>--- conformance-case
      *> id: 2014-GR-8_5_1_5_3-p4
      *> rules: [2014-GR-8.5.1.5.3-p4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.5.3 p4 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 B1 PIC 1(3) USAGE BIT.
          05 C1 PIC X.
          05 B2 PIC 1(3) USAGE BIT.
       01 S TYPE T.
       01 N PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(S) TO N
           DISPLAY N
           STOP RUN.
