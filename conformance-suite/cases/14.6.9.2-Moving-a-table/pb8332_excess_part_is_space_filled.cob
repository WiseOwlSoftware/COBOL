      *>--- conformance-case
      *> id: pb8332_excess_part_is_space_filled
      *> rules: [GR-14.9.25.4-9, GR-14.6.9.4-p1, GR-14.6.9.2-2,
      *>    GR-14.6.9.2-p3, GR-14.6.9.3-p2, GR-8.1.2-p14,
      *>    GR-8.8.4.2.17-p1, 2014-GR-14.6.9-2, 2014-GR-8.5.1.9-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the group moves carry the bytes of national items,
      *> whose representation is the implementor's (13.18.60.4 GR6).
      *>
      *> kb/Work PB8332: a variable-length group moved to a longer
      *> group that holds national items.
      *>
      *> ISO 14.9.25.4 GR9b: the excess part of the receiver is filled
      *> so: a dynamic-capacity table by 14.6.9.4 ("the current
      *> capacity of the dynamic table is unaffected, and each element
      *> of the dynamic table is space-filled"), and "All other
      *> character positions are filled with space characters". 8.1.2
      *> has "a single national coded character value used for the
      *> figurative constant SPACE, for space filling of national data
      *> items", so a position of a national item takes that value and
      *> the item is equal to SPACES. A numeric or a bit item has no
      *> space of its own: its bytes are alphanumeric spaces, and a
      *> group over them is equal to SPACES.
      *>
      *> 1   the excess of L: an item, a numeric item of usage national,
      *>     an alphanumeric item, a table, a table of groups, bytes of
      *>     usage display, bit, binary and packed-decimal.
      *> 2   L is equal to its sender, by 8.8.4.2.17 and 8.8.4.2.7: the
      *>     shorter operand is extended with those spaces. "!" in the
      *>     excess part makes them unequal.
      *> 3   the excess of a national group.
      *> 4   the excess of a variable-length group: the capacity of LU
      *>     and of LW stays 2, and their elements are spaces.
      *> 5   14.6.9.2: elements the sending table lacks "are space
      *>     filled"; the element is a group with a national item, and
      *>     in 6 the table grows to its minimum capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VP PIC X(3) VALUE "abc".
          05 VT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
       01 L.
          05 LP PIC X(3).
          05 LT PIC N USAGE NATIONAL OCCURS 2.
          05 LN PIC N(2) USAGE NATIONAL.
          05 L9 PIC 9(2) USAGE NATIONAL.
          05 LX PIC X(2).
          05 LM PIC N(2) USAGE NATIONAL OCCURS 2.
          05 LG OCCURS 2.
             10 GN PIC N USAGE NATIONAL.
             10 GX PIC X.
          05 LR.
             10 R9 PIC 9(3).
             10 RB PIC 1(8) USAGE BIT.
             10 R5 PIC 9(4) COMP-5.
             10 R3 PIC 9(3) COMP-3.
       01 LA REDEFINES L.
          05 FILLER PIC X(11).
          05 A9 PIC N(2) USAGE NATIONAL.
          05 FILLER PIC X(24).
       01 W.
          05 WP PIC N USAGE NATIONAL VALUE N"p".
          05 WT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN WC FROM 1 TO 6.
       01 NG GROUP-USAGE NATIONAL.
          05 NP PIC N.
          05 NT PIC N OCCURS 2.
          05 NQ PIC N(3).
       01 LV.
          05 LVP PIC X(3).
          05 LVT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN LC FROM 1 TO 6.
          05 LVN PIC N(2) USAGE NATIONAL.
          05 LU PIC N(2) USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN UC FROM 1 TO 6.
          05 LW OCCURS DYNAMIC CAPACITY IN XC FROM 1 TO 6.
             10 LWN PIC N USAGE NATIONAL.
             10 LWX PIC X.
       01 E1.
          05 EP PIC X VALUE "p".
          05 ET OCCURS DYNAMIC CAPACITY IN EC1 FROM 1 TO 6.
             10 EN PIC N USAGE NATIONAL.
             10 EX PIC X.
          05 EQ PIC X VALUE "q".
       01 E2.
          05 FP PIC X.
          05 FT OCCURS 3.
             10 FN PIC N USAGE NATIONAL.
             10 FX PIC X.
          05 FQ PIC X.
       01 E3.
          05 HP PIC X.
          05 HT OCCURS DYNAMIC CAPACITY IN HC FROM 3 TO 6.
             10 HN PIC N USAGE NATIONAL.
             10 HX PIC X.
          05 HQ PIC X.
       01 N PIC 9.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 1. MOVE N"n" TO VT (1).
           MOVE ALL "-" TO L. MOVE V TO L.
           IF LP = "abc" AND LT (1) = N"n" AND LT (2) = SPACES
              AND LN = SPACES AND A9 = SPACES AND LX = SPACES
              DISPLAY "1 ITEMS" ELSE DISPLAY "1 ?".
           IF LM (1) = SPACES AND LM (2) = N"  "
              AND GN (1) = SPACES AND GN (2) = N" " AND GX (2) = " "
              DISPLAY "1 TABLES" ELSE DISPLAY "1 ? TABLES".
           IF LR = SPACES DISPLAY "1 BYTES" ELSE DISPLAY "1 ? BYTES".
           IF V = L AND L = V DISPLAY "2 EQUAL" ELSE DISPLAY "2 ?".
           MOVE "!" TO GX (2).
           IF V = L DISPLAY "2 ?" ELSE DISPLAY "2 UNEQUAL".
           MOVE N"t" TO WT (1). MOVE ALL N"-" TO NG. MOVE W TO NG.
           IF NP = N"p" AND NT (1) = N"t" AND NT (2) = SPACES
              AND NQ = SPACES AND W = NG
              DISPLAY "3 NATIONAL GROUP" ELSE DISPLAY "3 ?".
           SET LC TO 2. SET UC TO 2. SET XC TO 2.
           MOVE N"xx" TO LVN LU (1) LU (2).
           MOVE N"y" TO LWN (1) LWN (2). MOVE "z" TO LWX (1) LWX (2).
           MOVE V TO LV. MOVE LC TO N. MOVE UC TO M.
           DISPLAY "4 " LVP N M WITH NO ADVANCING.
           MOVE XC TO M. DISPLAY M.
           IF LVN = SPACES AND LU (1) = SPACES AND LU (2) = SPACES
              AND LWN (1) = SPACES AND LWN (2) = SPACES
              AND LWX (2) = SPACES AND V = LV
              DISPLAY "4 VARIABLE" ELSE DISPLAY "4 ?".
           MOVE N"n" TO EN (1). MOVE "x" TO EX (1).
           MOVE E1 TO E2.
           IF FN (1) = N"n" AND FN (2) = SPACES AND FN (3) = SPACES
              AND FX (1) = "x" AND FX (3) = " " AND FQ = "q"
              AND E1 = E2
              DISPLAY "5 GROUP ELEMENTS" ELSE DISPLAY "5 ?".
           MOVE E1 TO E3. MOVE HC TO N.
           IF HN (1) = N"n" AND HN (2) = SPACES AND HN (3) = SPACES
              AND HX (3) = " " AND HQ = "q" AND E1 = E3 AND E2 = E3
              DISPLAY "6 MINIMUM " N ELSE DISPLAY "6 ?".
           STOP RUN.
