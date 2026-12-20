      *>--- conformance-case
      *> id: 2002-GR-14_6_6-4
      *> rules: [2002-GR-14.6.6-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.6 GR4 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 TB VALUE "102030".
          05 T PIC 99 OCCURS 3 TIMES.
       01 A PIC 9 VALUE 7.
       01 B PIC 99 VALUE 1.
       01  I-E PIC X.
       01  T-E1 PIC Z9.
       01  T-E2 PIC Z9.
       01  A-E PIC X.
       01  B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO I T(I).
           MOVE I TO I-E
           MOVE T (1) TO T-E1
           MOVE T (2) TO T-E2
           DISPLAY I-E " " T-E1 " " T-E2.
           ADD 5 TO A B
               ON SIZE ERROR DISPLAY "SE"
           END-ADD.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY A-E " " B-E.
           STOP RUN.
