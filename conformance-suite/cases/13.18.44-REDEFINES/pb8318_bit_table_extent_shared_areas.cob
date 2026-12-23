      *>--- conformance-case
      *> id: pb8318_bit_table_extent_shared_areas
      *> rules: [GR-13.18.44.4-1, GR-13.18.44.4-2, GR-8.5.1.6.3-p1, GR-13.18.45.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the bits of an alphanumeric character depend on the
      *> implementor's coded character set (§2023:8.1.3.2 GR1).
      *>
      *> kb/Work PB8318: the extent of a bit table that redefines an item, in
      *> an EXTERNAL and a BASED record, an argument, a typed record, a bit
      *> group, a redefinition inside a redefinition, and a RENAMES range.
      *>
      *> ISO 13.18.44.4 GR1 states the storage association in bits: it
      *> "continues over an area sufficient to contain the number of bits
      *> required by the data item referenced by the subject of the entry".
      *> 8.5.1.6.3 aligns a bit item that follows one of its level "at the
      *> next bit position in storage", so the occurrences of
      *> PIC 1(4) USAGE BIT OCCURS 2 are the 8 bits of one character, and the
      *> item after the redefined one starts at the next character.
      *>
      *> Bits used: "A" 01000001, "D" 01000100, "Q" 01010001, "W" 01010111,
      *> "Z" 01011010.
      *>  1 the second half of Z becomes 0101 = "U".
      *>  S the called program stores 0111 in it: "W", and "!" after it.
      *>  2, 3 the argument by reference has them, the one by content has not
      *>    (T keeps what the first call left).
      *>  4 the called program stored "?" in the EXTERNAL record's last item.
      *>  5, 6 the BASED record over T: the last pair of W, 11, becomes 01.
      *>  7 an allocated BASED record is two characters.
      *>  8, 9 H5 (4), the second half of C, 0011, becomes 0001 = "A"; the
      *>    seventh bit of A becomes 1 = "C"; I after the area keeps E.
      *> 10, 11 a bit group: C4 (2) is the last pair of the first byte.
      *> 12, 13 RENAMES from the redefined item: the last two characters.
      *> 14 the typed record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318SA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB8318-E EXTERNAL.
          05 EX PIC X.
          05 EB REDEFINES EX PIC 1(4) USAGE BIT OCCURS 2.
          05 EA PIC X.
       01 T.
          05 X PIC X.
          05 B REDEFINES X PIC 1(4) USAGE BIT OCCURS 2.
          05 A PIC X.
       01 PT USAGE POINTER.
       01 BS BASED.
          05 BX PIC X.
          05 BB REDEFINES BX PIC 1(2) USAGE BIT OCCURS 4.
          05 BA PIC X.
       01 G.
          05 H PIC X(4).
          05 HR REDEFINES H.
             10 H1 PIC X.
             10 H2 REDEFINES H1 PIC 1 USAGE BIT OCCURS 8.
             10 H3 PIC XX.
             10 H4 REDEFINES H3.
                15 H5 PIC 1(4) USAGE BIT OCCURS 4.
             10 H6 PIC X.
          05 I PIC X.
       01 BGR GROUP-USAGE BIT.
          05 C1 PIC 1(4) USAGE BIT.
          05 C2 REDEFINES C1 PIC 1 USAGE BIT OCCURS 4.
          05 C3 PIC 1(4) USAGE BIT.
          05 C4 REDEFINES C3 PIC 1(2) USAGE BIT OCCURS 2.
          05 C5 PIC 1(8) USAGE BIT.
       01 RN.
          05 R1 PIC 1 USAGE BIT OCCURS 16.
          05 R2 PIC X.
          05 R3 REDEFINES R2 PIC 1(4) USAGE BIT OCCURS 2.
          05 R4 PIC X.
          66 R5 RENAMES R2 THRU R4.
       01 TY TYPEDEF.
          05 Y1 PIC X.
          05 Y2 REDEFINES Y1 PIC 1(4) USAGE BIT OCCURS 2.
          05 Y3 PIC X.
       01 YY TYPE TY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ZQ" TO PB8318-E. MOVE B"0101" TO EB (2).
           DISPLAY "1 [" PB8318-E "]" EA. CALL "PB8318SAS" USING T.
           DISPLAY "2 [" T "]" A B (2).
           CALL "PB8318SAS" USING BY CONTENT T. DISPLAY "3 [" T "]".
           DISPLAY "4 [" PB8318-E "]".
           SET ADDRESS OF BS TO ADDRESS OF T.
           DISPLAY "5 [" BS "]" BA BB (4). MOVE B"01" TO BB (4).
           DISPLAY "6 [" T "]".
           ALLOCATE BS INITIALIZED. MOVE "ZW" TO BS.
           DISPLAY "7 [" BS "]" BA FUNCTION LENGTH (BS).
           MOVE "ABCDE" TO G.
           DISPLAY "8 [" G "]" I H6 H3 H5 (4) H2 (8).
           MOVE B"0001" TO H5 (4). MOVE B"1" TO H2 (7).
           DISPLAY "9 [" G "]" I.
           MOVE B"0100000101000010" TO BGR.
           DISPLAY "10[" BGR "]" C5 " " C4 (2) C2 (2)
               FUNCTION LENGTH (BGR) FUNCTION BYTE-LENGTH (BGR).
           MOVE B"10" TO C4 (2). DISPLAY "11[" BGR "]".
           MOVE "ABCD" TO RN. DISPLAY "12[" RN "]" R5 R4 R3 (2).
           MOVE "xy" TO R5. DISPLAY "13[" RN "]".
           MOVE "ZQ" TO YY. DISPLAY "14[" YY "]" Y3.
           STOP RUN.
       END PROGRAM PB8318SA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318SAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB8318-E EXTERNAL.
          05 EX PIC X.
          05 EB REDEFINES EX PIC 1(4) USAGE BIT OCCURS 2.
          05 EA PIC X.
       LINKAGE SECTION.
       01 L.
          05 LX PIC X.
          05 LB REDEFINES LX PIC 1(4) USAGE BIT OCCURS 2.
          05 LA PIC X.
       PROCEDURE DIVISION USING L.
       P. MOVE "ZQ" TO L. MOVE B"0111" TO LB (2). MOVE "!" TO LA.
          DISPLAY "S [" L "]" LA. MOVE "?" TO EA.
          GOBACK.
       END PROGRAM PB8318SAS.
