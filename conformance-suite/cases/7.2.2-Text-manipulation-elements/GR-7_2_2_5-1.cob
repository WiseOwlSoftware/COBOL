      *>--- conformance-case
      *> id: GR-7_2_2_5-1
      *> rules: [GR-7.2.2.5-1, GR-7.2.2.3-p2, GR-7.2.2.5-p1,
      *>    2014-GR-7.2.1.4-1, 2002-GR-7.1.1.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.5 GR1 (Text manipulation elements). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The parentheses separate "except within alphanumeric or
      *> national literals": lines 3 and 4 keep IDX in a literal of
      *> each class. N5 is described before the REPLACE statement acts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXTWRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX PIC 9 VALUE 1.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES.
       01 STR PIC X(6) VALUE "PQRSTU".
       01 N5 PIC N(5) VALUE N"(IDX)".
       PROCEDURE DIVISION.
           REPLACE ==IDX== BY ==3==.
           DISPLAY ELT(IDX)
           DISPLAY STR(2:IDX)
           DISPLAY "(IDX)"
           IF N5 = N"(IDX)" DISPLAY "NATIONAL KEPT"
           ELSE DISPLAY "NATIONAL CHANGED" END-IF
           STOP RUN.
