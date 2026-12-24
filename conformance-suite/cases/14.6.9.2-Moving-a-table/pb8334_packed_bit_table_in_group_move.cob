      *>--- conformance-case
      *> id: pb8334_packed_bit_table_in_group_move
      *> rules: [GR-8.5.1.12.2-p2, GR-14.6.9.2-1, GR-14.6.9.2-2,
      *>    GR-14.6.9.3-p2, GR-8.5.1.6.3-p1, GR-14.2.3-8,
      *>    2014-GR-14.6.9-2, 2014-GR-8.5.1.9-1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the device form of a boolean item in DISPLAY is
      *> the implementor's (14.9.11.4 GR1).
      *>
      *> kb/Work PB8334: a fixed table of bit items whose occurrences
      *> share bytes, opposite a dynamic-capacity table.
      *>
      *> ISO 8.5.1.12.2: two tables correspond if "they occupy the same
      *> relative byte positions within their groups"; each T below
      *> starts at byte 1 and shares no byte with another item.
      *> 8.5.1.12.3: they match when "the byte length of their elements
      *> is equal and their elements are compatible". The length in
      *> bytes of an element of 4 bits is 1 in both tables (15.14.4:
      *> a length that is no whole number of bytes is rounded up), and
      *> the elements have one description. So 14.6.9.2 moves element
      *> by element.
      *>
      *> 1   V has three occurrences and R four: the fourth is space
      *>     filled. A space is 00100000, and an element of 4 bits holds
      *>     0010, as an ALIGNED one does. The groups are equal
      *>     (14.6.9.3: the remaining element "with spaces").
      *> 2   R to V: the capacity becomes 4.
      *> 3   a table of three occurrences, whose last byte is half used,
      *>     gives the capacity 3.
      *> 4   elements of 12 bits, two bytes each in the dynamic table.
      *> 5   elements that are bit groups.
      *> 6   elements of 2 bits: a space gives 00.
      *> 7   by reference, V with one occurrence as an argument opposite
      *>     a packed formal (14.2.3 GR8). The callee stores in the
      *>     third occurrence what it already saw there, so the table
      *>     has three occurrences (8.5.1.9.3) and not the fourth, which
      *>     is in the same byte.
      *> 8   R by reference opposite a dynamic formal.
      *> 9   an OCCURS DEPENDING table with 3 and with 1 occurrences in
      *>     use gives those capacities (8.5.1.12.3: "the value of the
      *>     DEPENDING operand"), not that of its whole bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8334.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VP PIC X VALUE "P".
          05 VT PIC 1(4) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
          05 VQ PIC X VALUE "Q".
       01 R.
          05 RP PIC X.
          05 RT PIC 1(4) USAGE BIT OCCURS 4.
          05 RQ PIC X.
       01 S.
          05 SP PIC X VALUE "p".
          05 ST PIC 1(4) USAGE BIT OCCURS 3.
          05 SQ PIC X VALUE "q".
       01 W.
          05 WP PIC X VALUE "P".
          05 WT PIC 1(12) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN WC FROM 1 TO 6.
          05 WQ PIC X VALUE "Q".
       01 Y.
          05 YP PIC X.
          05 YT PIC 1(12) USAGE BIT OCCURS 3.
          05 YQ PIC X.
       01 G.
          05 GP PIC X VALUE "P".
          05 GT GROUP-USAGE BIT OCCURS DYNAMIC
             CAPACITY IN GC FROM 1 TO 6.
             10 GA PIC 1.
             10 GB PIC 1(2).
          05 GQ PIC X VALUE "Q".
       01 H.
          05 HP PIC X.
          05 HT GROUP-USAGE BIT OCCURS 4.
             10 HA PIC 1.
             10 HB PIC 1(2).
          05 HQ PIC X.
       01 J.
          05 JP PIC X VALUE "P".
          05 JT PIC 1(2) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN JC FROM 1 TO 6.
          05 JQ PIC X VALUE "Q".
       01 K.
          05 KP PIC X.
          05 KT PIC 1(2) USAGE BIT OCCURS 5.
          05 KQ PIC X.
       01 O.
          05 OC PIC 9.
          05 OT PIC 1(4) USAGE BIT OCCURS 1 TO 4 DEPENDING ON OC.
       01 L.
          05 LC PIC 9.
          05 LT PIC 1(4) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN LN FROM 1 TO 6.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 3. MOVE B"1010" TO VT (1).
           MOVE B"0101" TO VT (2). MOVE B"1111" TO VT (3).
           MOVE V TO R.
           DISPLAY "1 " RP RT (1) RT (2) RT (3) RT (4) RQ.
           IF V = R AND R = V DISPLAY "1 EQUAL" ELSE DISPLAY "1 ?".
           MOVE B"1001" TO RT (4). MOVE "r" TO RQ.
           IF V = R DISPLAY "2 ?" ELSE DISPLAY "2 UNEQUAL".
           MOVE R TO V. MOVE VC TO N.
           DISPLAY "2 " VP VT (1) VT (2) VT (3) VT (4) VQ N.
           IF V = R DISPLAY "2 EQUAL" ELSE DISPLAY "2 ?".
           MOVE B"0001" TO ST (1). MOVE B"0010" TO ST (2).
           MOVE B"0100" TO ST (3).
           MOVE S TO V. MOVE VC TO N.
           DISPLAY "3 " VP VT (1) VT (2) VT (3) VQ N.
           IF S = V DISPLAY "3 EQUAL" ELSE DISPLAY "3 ?".
           SET WC TO 2. MOVE B"101010101011" TO WT (1).
           MOVE B"110011001101" TO WT (2).
           MOVE W TO Y.
           DISPLAY "4 " YP YT (1) YT (2) YT (3) YQ.
           IF W = Y DISPLAY "4 EQUAL" ELSE DISPLAY "4 ?".
           MOVE B"111100001111" TO YT (3). MOVE Y TO W.
           MOVE WC TO N.
           DISPLAY "4 " WT (1) WT (2) WT (3) WQ N.
           SET GC TO 3. MOVE B"1" TO GA (1) GA (3).
           MOVE B"0" TO GA (2). MOVE B"01" TO GB (1) GB (2).
           MOVE B"10" TO GB (3).
           MOVE G TO H.
           DISPLAY "5 " HP HA (1) HB (1) " " HA (2) HB (2) " "
              HA (3) HB (3) " " HA (4) HB (4) HQ.
           MOVE B"11" TO HB (4). MOVE H TO G. MOVE GC TO N.
           DISPLAY "5 " GA (3) GB (3) " " GA (4) GB (4) GQ N.
           SET JC TO 1. MOVE B"11" TO JT (1). MOVE J TO K.
           DISPLAY "6 " KP KT (1) KT (2) KT (5) KQ.
           IF J = K DISPLAY "6 EQUAL" ELSE DISPLAY "6 ?".
           SET VC TO 1. MOVE B"1110" TO VT (1).
           CALL "PB8334A" AS NESTED USING BY REFERENCE V.
           MOVE VC TO N.
           DISPLAY "7 " VP VT (1) VT (3) VQ N.
           CALL "PB8334B" AS NESTED USING BY REFERENCE R.
           DISPLAY "8 " RP RT (1) RT (2) RT (3) RT (4) RQ.
           MOVE 4 TO OC. MOVE B"1111" TO OT (1) OT (2) OT (3) OT (4).
           MOVE 3 TO OC. MOVE O TO L. MOVE LN TO N.
           DISPLAY "9 " LC LT (1) LT (3) N.
           IF O = L DISPLAY "9 EQUAL" ELSE DISPLAY "9 ?".
           MOVE 1 TO OC. MOVE O TO L. MOVE LN TO N.
           DISPLAY "9 " LC LT (1) N.
           IF O = L DISPLAY "9 EQUAL" ELSE DISPLAY "9 ?".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8334A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X.
          05 AT1 PIC 1(4) USAGE BIT OCCURS 4.
          05 AQ PIC X.
       PROCEDURE DIVISION USING BY REFERENCE A.
       MAIN-P.
           DISPLAY "A " AP AT1 (1) AT1 (2) AT1 (3) AT1 (4) AQ.
           MOVE B"0010" TO AT1 (3). MOVE "a" TO AQ.
           GOBACK.
       END PROGRAM PB8334A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8334B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 B.
          05 BP PIC X.
          05 BT PIC 1(4) USAGE BIT OCCURS DYNAMIC
             CAPACITY IN BC FROM 1 TO 6.
          05 BQ PIC X.
       PROCEDURE DIVISION USING BY REFERENCE B.
       MAIN-P.
           MOVE BC TO N.
           DISPLAY "B " BP BT (1) BT (2) BT (3) BT (4) BQ N.
           MOVE B"0110" TO BT (2). MOVE "b" TO BQ.
           GOBACK.
       END PROGRAM PB8334B.
       END PROGRAM PB8334.
