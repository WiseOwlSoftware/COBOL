      *>--- conformance-case
      *> id: 2002-GR-14_6_5-4-2
      *> rules: [2002-GR-14.6.5-4, 2014-GR-14.7.5-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.5 GR4 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORR4X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTRREC IS TYPEDEF STRONG.
          05 PT USAGE POINTER.
          05 MP PIC X(3).
       01 GS.
          05 P   PIC X(2) VALUE "PP".
          05 Y1  PIC X(2) VALUE "BB".
          05 Z1  REDEFINES Y1 PIC X(2).
          05 W2  PIC X(2) VALUE "WW".
          05 IX1 USAGE INDEX.
       01 GR.
          05 P   PIC X(2) VALUE "pp".
          05 Z1  PIC X(2) VALUE "zz".
          05 V2  PIC X(2) VALUE "vv".
          05 W2  REDEFINES V2 PIC X(2).
          05 IX1 USAGE INDEX.
       01 Q1 TYPE PTRREC.
       01 Q2 TYPE PTRREC.
       01 N PIC 9.
       01 TGT PIC X.
       01 TB.
          05 TE PIC X OCCURS 9 INDEXED BY IDX.
       PROCEDURE DIVISION.
           SET IDX TO 2
           SET IX1 OF GS TO IDX
           SET IDX TO 5
           SET IX1 OF GR TO IDX
           SET PT OF Q1 TO ADDRESS OF TGT
           MOVE "AAA" TO MP OF Q1
           MOVE "BBB" TO MP OF Q2
           MOVE CORRESPONDING GS TO GR
           MOVE CORRESPONDING Q1 TO Q2
           DISPLAY "P=" P OF GR
           DISPLAY "Z1=" Z1 OF GR
           DISPLAY "V2=" V2 OF GR
           SET IDX TO IX1 OF GR
           SET N TO IDX
           DISPLAY "IX1=" N
           DISPLAY "MP=" MP OF Q2
           IF PT OF Q2 = NULL
               DISPLAY "PT=NULL"
           ELSE
               DISPLAY "PT=SET"
           END-IF
           STOP RUN.
