      *>--- conformance-case
      *> id: GR-8_5_1_6_3-p3
      *> rules: [GR-8.5.1.6.3-p3, 2014-GR-8.5.1.5.3-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3. A level 1 item, a level 1 bit group and a level 77 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N23BITLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B01 PIC 1(3) USAGE BIT VALUE B"101".
       01 R01 REDEFINES B01 PIC X.
       77 B77 PIC 1(4) USAGE BIT.
       01 GB GROUP-USAGE BIT.
          05 GB1 PIC 1(3).
       01 GX REDEFINES GB PIC X.
       01 P USAGE POINTER.
       01 X1 PIC X BASED.
       PROCEDURE DIVISION.
           MOVE X"41" TO R01
           IF B01 = B"010" DISPLAY "ITEM FIRST BIT" END-IF
           MOVE X"41" TO GX
           IF GB1 = B"010" DISPLAY "GROUP FIRST BIT" END-IF
           SET P TO ADDRESS OF B77
           SET ADDRESS OF X1 TO P
           MOVE X"41" TO X1
           IF B77 = B"0100" DISPLAY "77 FIRST BIT" END-IF
           STOP RUN.
