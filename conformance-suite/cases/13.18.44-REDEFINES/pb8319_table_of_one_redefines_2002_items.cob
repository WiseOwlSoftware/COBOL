      *>--- conformance-case
      *> id: pb8319_table_of_one_redefines_2002_items
      *> rules: [GR-13.18.44.4-1, GR-13.18.44.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a boolean or national item in DISPLAY
      *> is the implementor's (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8319: a table of one occurrence that redefines a bit, a
      *> national, a boolean or a BINARY-LONG item, in a type, in local storage
      *> and as an argument.
      *>
      *> ISO 13.18.44.4 GR2: "the data-name associated with any of those data
      *> description entries may be used to reference that storage area". Each
      *> line shows a store through the one name read through the other. B1
      *> and B2 share a byte, and T2 begins inside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8319T2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1.
          05 B1 PIC 1(4) USAGE BIT VALUE B"0110".
          05 T1 REDEFINES B1 PIC 1(4) USAGE BIT OCCURS 1.
          05 B2 PIC 1(4) USAGE BIT VALUE B"0011".
          05 T2 REDEFINES B2 PIC 1(4) USAGE BIT OCCURS 1.
          05 N1 PIC N(2) VALUE N"ab".
          05 T3 REDEFINES N1 PIC N(2) OCCURS 1.
          05 D1 PIC 1(3) VALUE B"101".
          05 T4 REDEFINES D1 PIC 1(3) OCCURS 1.
          05 L1 BINARY-LONG VALUE 70000.
          05 T5 REDEFINES L1 BINARY-LONG OCCURS 1.
          05 Z1 PIC X VALUE "z".
       01 E1 PIC 9(5).
       01 TT TYPEDEF.
          05 TX PIC XX.
          05 TR REDEFINES TX PIC XX OCCURS 1.
       01 TV TYPE TT.
       LOCAL-STORAGE SECTION.
       01 V2.
          05 LX PIC XX VALUE "LS".
          05 LT REDEFINES LX PIC XX OCCURS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " T1 (1) T2 (1) " " T3 (1) " " T4 (1).
           MOVE B"1001" TO T1 (1). MOVE B"1111" TO T2 (1).
           DISPLAY "2 " B1 B2 Z1.
           MOVE N"cd" TO T3 (1). MOVE B"010" TO T4 (1).
           DISPLAY "3 " N1 " " D1.
           SUBTRACT 1 FROM T5 (1). MOVE L1 TO E1. DISPLAY "4 " E1.
           MOVE "ty" TO TR (1). DISPLAY "5 " TV.
           DISPLAY "6 " LT (1). MOVE "ls" TO LT (1).
           DISPLAY "7 " V2.
           CALL "PB8319TS" USING T3 (1) T4 (1).
           DISPLAY "8 " N1 " " D1 Z1.
           STOP RUN.
       END PROGRAM PB8319T2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8319TS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC N(2).
       01 P2 PIC 1(3).
       PROCEDURE DIVISION USING P1 P2.
       SUB-P.
           MOVE N"ef" TO P1. MOVE B"111" TO P2.
           GOBACK.
       END PROGRAM PB8319TS.
