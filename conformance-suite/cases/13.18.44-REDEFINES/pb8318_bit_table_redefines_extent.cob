      *>--- conformance-case
      *> id: pb8318_bit_table_redefines_extent
      *> rules: [GR-13.18.44.4-1, GR-13.18.44.4-2, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the bits of an alphanumeric character depend on the
      *> implementor's coded character set (§2023:8.1.3.2 GR1).
      *>
      *> kb/Work PB8318: a bit table that redefines an item takes its bits.
      *>
      *> ISO 13.18.44.4 GR1 states the storage association in bits: it
      *> "continues over an area sufficient to contain the number of bits
      *> required by the data item referenced by the subject of the entry".
      *> 8.5.1.6.3 aligns a bit item that follows one of its level "at the
      *> next bit position in storage", so the occurrences of
      *> PIC 1(4) USAGE BIT OCCURS 2 are the 8 bits of one character, and the
      *> item after the redefined one starts at the next character.
      *>
      *> A table counted as one byte for each occurrence moves the items after
      *> it: A, AG, AU and the rest are then a space, and the group shows the
      *> characters of the extra bytes.
      *>
      *> Bits used: "A" 01000001, "B" 01000010, "C" 01000011, "D" 01000100,
      *> "Q" 01010001, "Y" 01011001, "Z" 01011010.
      *>  1 B (1) and B (2) are the halves of Z.
      *>  2 a store in A leaves two characters: ZR.
      *>  3 the second half of Z becomes 0101: 01010101 = "U".
      *>  4 the last bit of Z becomes 1: 01011011 = "[".
      *>  5 five occurrences of 3 bits in "AB": 010 000 010 100 001.
      *>  6 the second half of B becomes 0101 through a table in a table: "R".
      *>  7 a table of 4-bit bit groups: the third group of "AB" is the first
      *>    half of B, which becomes 0101: "R"; the fourth is 0010.
      *>  8 ALIGNED occurrences each start a byte: 010 of A and 010 of B.
      *>  9 two bit tables over one bit item: the last pair of A stays 01.
      *> 10 a bit item redefined inside a byte: 0100 becomes 0110 and the item
      *>    after it 0010: 01100010 = "b".
      *> 11 the table inside a table: the last pair of C becomes 10 = "B".
      *> 12 to 14 a group move and a comparison see the same two characters.
      *> 15 INITIALIZE makes X a space, 00100000, and A a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 X PIC X.
          05 B REDEFINES X PIC 1(4) USAGE BIT OCCURS 2.
          05 A PIC X.
       01 T8.
          05 X8 PIC X.
          05 B8 REDEFINES X8 PIC 1 USAGE BIT OCCURS 8.
          05 A8 PIC X.
       01 T3.
          05 X3 PIC XX.
          05 B3 REDEFINES X3 PIC 1(3) USAGE BIT OCCURS 5.
          05 A3 PIC X.
       01 TG.
          05 XG PIC XXX.
          05 BG REDEFINES XG OCCURS 3.
             10 BG1 PIC 1(4) USAGE BIT OCCURS 2.
          05 AG PIC X.
       01 TU.
          05 XU PIC XX.
          05 BU REDEFINES XU GROUP-USAGE BIT OCCURS 4.
             10 BU1 PIC 1(3) USAGE BIT.
             10 BU2 PIC 1 USAGE BIT.
          05 AU PIC X.
       01 TA.
          05 XA PIC XX.
          05 BA REDEFINES XA PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
          05 AA PIC X.
       01 TR.
          05 BR PIC 1(8) USAGE BIT.
          05 CR REDEFINES BR PIC 1 USAGE BIT OCCURS 8.
          05 DR REDEFINES BR PIC 1(2) USAGE BIT OCCURS 4.
          05 AR PIC X.
       01 TM.
          05 BM PIC 1(4) USAGE BIT.
          05 CM REDEFINES BM PIC 1 USAGE BIT OCCURS 4.
          05 DM PIC 1(4) USAGE BIT.
          05 AM PIC X.
       01 TN.
          05 KN OCCURS 2.
             10 XN PIC X.
             10 BN REDEFINES XN PIC 1(2) USAGE BIT OCCURS 4.
             10 AN PIC X.
       01 TC PIC X(2).
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ZQ" TO T.
           DISPLAY "1 [" A "][" T "]" B (1) " " B (2).
           MOVE "R" TO A.
           DISPLAY "2 [" T "]" FUNCTION LENGTH (T)
               FUNCTION BYTE-LENGTH (T).
           MOVE B"0101" TO B (2). DISPLAY "3 [" T "]".
           MOVE "ZQ" TO T8. MOVE B"1" TO B8 (8).
           DISPLAY "4 [" T8 "]" A8 B8 (2) B8 (4) B8 (7).
           MOVE "ABC" TO T3.
           DISPLAY "5 [" T3 "]" A3 B3 (1) B3 (3) B3 (5).
           MOVE "ABCD" TO TG. MOVE B"0101" TO BG1 (2 1).
           DISPLAY "6 [" TG "]" AG BG1 (3 2).
           MOVE "ABC" TO TU. MOVE B"0101" TO BU (3).
           DISPLAY "7 [" TU "]" AU BU1 (4) BU2 (4).
           MOVE "ABC" TO TA.
           DISPLAY "8 [" TA "]" AA BA (1) BA (2).
           MOVE "ABC" TO TR. MOVE B"01" TO DR (4).
           DISPLAY "9 [" TR "]" AR CR (8) DR (4).
           MOVE "AB" TO TM. MOVE B"1" TO CM (3). MOVE B"0010" TO DM.
           DISPLAY "10[" TM "]" AM CM (2).
           MOVE "ABCD" TO TN. MOVE B"10" TO BN (2 4).
           DISPLAY "11[" TN "]" AN (1) AN (2) BN (1 4).
           MOVE T TO TC. DISPLAY "12[" TC "]".
           IF T = TC DISPLAY "13 EQ" ELSE DISPLAY "13 NE".
           MOVE "YZ" TO TC. MOVE TC TO T. DISPLAY "14[" T "]" A.
           INITIALIZE T. DISPLAY "15[" A "]" B (1) B (2).
           STOP RUN.
