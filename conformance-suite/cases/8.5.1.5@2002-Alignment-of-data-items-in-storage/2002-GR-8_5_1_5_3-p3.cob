      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p3
      *> rules: [2002-GR-8.5.1.5.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p3 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(8) USAGE BIT.
       01 X1 REDEFINES B1 PIC X.
       01 B2 PIC 1(8) USAGE BIT.
       01 X2 REDEFINES B2 PIC X.
       01 G USAGE BIT.
          05 G1 PIC 1(4).
          05 G2 PIC 1(4).
       01 GX REDEFINES G PIC X.
       PROCEDURE DIVISION.
           MOVE B"01000001" TO B1
           MOVE B"00000000" TO B2
           MOVE X1 TO X2
           IF B2 = B"01000001"
               DISPLAY "ITEM ALIGNED"
           ELSE
               DISPLAY "ITEM MISALIGNED"
           END-IF
           MOVE B"0000" TO G1
           MOVE B"0000" TO G2
           MOVE X1 TO GX
           IF G1 = B"0100" AND G2 = B"0001"
               DISPLAY "GROUP ALIGNED"
           ELSE
               DISPLAY "GROUP MISALIGNED"
           END-IF
           STOP RUN.
